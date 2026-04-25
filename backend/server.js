const express = require('express');
const http = require('http');
const socketIO = require('socket.io');
const cors = require('cors');
const fs = require('fs');
const path = require('path');
const { exec } = require('child_process');
const OpenAI = require('openai');
const dotenv = require('dotenv');

// Load env from current directory or parent
dotenv.config();
if (!process.env.GROQ_API_KEY) {
  dotenv.config({ path: path.join(__dirname, '.env') });
}
if (!process.env.GROQ_API_KEY) {
  dotenv.config({ path: path.join(__dirname, '../.env') });
}

console.log('--- Server Configuration ---');
console.log('GROQ_API_KEY presence:', !!process.env.GROQ_API_KEY);
if (process.env.GROQ_API_KEY) {
    console.log('GROQ_API_KEY snippet:', process.env.GROQ_API_KEY.substring(0, 7) + '...');
}
console.log('----------------------------');

const app = express();
const server = http.createServer(app);
const io = socketIO(server, {
  cors: { origin: "*", methods: ["GET", "POST"] }
});

const openai = new OpenAI({
  apiKey: process.env.GROQ_API_KEY,
  baseURL: 'https://api.groq.com/openai/v1',
});

// Helper to emit errors to client
const emitError = (socket, message) => {
  console.error(`❌ Emitting Error to Client: ${message}`);
  socket.emit('interview_error', { message });
};

app.use(cors());
app.use(express.json());

// Ensure temp directory exists
const tempDir = path.join(__dirname, 'temp_audio');
if (!fs.existsSync(tempDir)) {
  fs.mkdirSync(tempDir);
}

// Session store
const sessions = new Map();

// Helper to convert PCM to WAV using ffmpeg
const convertPcmToWav = (pcmPath, wavPath) => {
  return new Promise((resolve, reject) => {
    // PCM 16-bit, 16kHz, mono
    const command = `ffmpeg -y -f s16le -ar 16000 -ac 1 -i "${pcmPath}" "${wavPath}"`;
    exec(command, (error, stdout, stderr) => {
      if (error) {
        console.error(`ffmpeg error: ${error.message}`);
        return reject(error);
      }
      resolve();
    });
  });
};

io.on('connection', (socket) => {
  console.log('New client connected:', socket.id);
  
  // Debug listener
  socket.onAny((eventName, ...args) => {
    console.log(`📡 Event received: ${eventName}`, args);
  });

  socket.on('ping', () => {
    console.log('🏓 Ping received');
    socket.emit('pong');
  });
  socket.on('join_interview', (data) => {
    const { interviewId } = data || {};
    console.log(`📥 join_interview received. Data: ${JSON.stringify(data)}`);
    if (!interviewId) {
      console.log('⚠️ join_interview failed: No interviewId provided');
      return;
    }
    
    socket.join(`interview_${interviewId}`);
    
    if (!sessions.has(interviewId)) {
      sessions.set(interviewId, {
        chunks: [],
        history: [
          { role: 'system', content: 'You are an elite technical interviewer. Keep your questions concise, professional, and challenging. Evaluate the candidate based on their technical depth and clarity.' }
        ],
        questionCount: 0,
        maxQuestions: 5
      });
    }
    
    console.log(`👤 User joined interview: ${interviewId}`);
    socket.emit('joined', { status: 'success' });
  });

  // 2. Request Next Question
  socket.on('request_next_question', async (data) => {
    // Try to get interviewId from rooms or from data
    let interviewId = data?.interviewId;
    if (!interviewId) {
      interviewId = Array.from(socket.rooms).find(r => r.startsWith('interview_'))?.split('_')[1];
    }
    
    if (!interviewId) {
      return emitError(socket, "No active interview session found. Please join first.");
    }

    const session = sessions.get(interviewId);
    if (!session) {
      return emitError(socket, "Session expired or not found.");
    }

    try {
      console.log(`🤖 request_next_question received. Data: ${JSON.stringify(data)}`);
      console.log(`🏠 Current rooms: ${Array.from(socket.rooms).join(', ')}`);
      console.log(`🆔 Interview ID determined: ${interviewId}`);
      
      console.log(`🤖 Generating next question for ${interviewId}...`);
      
      if (!process.env.GROQ_API_KEY || process.env.GROQ_API_KEY.includes('your_')) {
        console.log(`⚠️ API Key Check Failed. Key exists: ${!!process.env.GROQ_API_KEY}`);
        return emitError(socket, "GROQ_API_KEY is not configured on the server. Please check .env file.");
      }

      session.questionCount++;
      
      const response = await openai.chat.completions.create({
        model: 'llama-3.3-70b-versatile',
        messages: [
          ...session.history,
          { role: 'user', content: `Generate question #${session.questionCount} for a Senior Flutter Developer interview. Keep it concise.` }
        ],
        max_tokens: 150,
      });

      const question = response.choices[0].message.content;
      session.history.push({ role: 'assistant', content: question });

      console.log(`📡 Emitting question to room interview_${interviewId}`);
      io.to(`interview_${interviewId}`).emit('receive_question', {
        question,
        questionNumber: session.questionCount,
        totalQuestions: session.maxQuestions
      });
      
      // Also emit directly to the socket just in case room join is slow
      socket.emit('receive_question', {
        question,
        questionNumber: session.questionCount,
        totalQuestions: session.maxQuestions
      });
      
      console.log(`✅ Sent question #${session.questionCount}`);
    } catch (error) {
      console.error('❌ Error generating question:', error);
      emitError(socket, error.message || "Failed to generate question");
    }
  });

  socket.on('audio_chunk', (data) => {
    const { interviewId, data: chunk } = data;
    const session = sessions.get(interviewId);
    if (session) {
      session.chunks.push(Buffer.from(chunk));
    }
  });

  socket.on('send_response', async (data) => {
    const { interviewId, responseText, action } = data;
    const session = sessions.get(interviewId);
    if (!session) return;

    if (action === 'finalize_response' || responseText) {
      try {
        console.log('Analyzing candidate response using Groq...');
        
        let textToAnalyze = responseText;
        
        if (!textToAnalyze && session.chunks.length > 0) {
          console.log(`Transcribing ${session.chunks.length} chunks using Groq Whisper...`);
          const pcmPath = path.join(tempDir, `${interviewId}.raw`);
          const wavPath = path.join(tempDir, `${interviewId}.wav`);
          
          fs.writeFileSync(pcmPath, Buffer.concat(session.chunks));
          await convertPcmToWav(pcmPath, wavPath);
          
          const transcription = await openai.audio.transcriptions.create({
            file: fs.createReadStream(wavPath),
            model: 'whisper-large-v3',
          });
          
          textToAnalyze = transcription.text;
          console.log(`✓ Transcribed: ${textToAnalyze}`);
          
          if (fs.existsSync(pcmPath)) fs.unlinkSync(pcmPath);
          if (fs.existsSync(wavPath)) fs.unlinkSync(wavPath);
        }

        session.chunks = [];

        if (!textToAnalyze) {
          textToAnalyze = "[No response detected]";
        }

        session.history.push({ role: 'user', content: `Candidate Response: ${textToAnalyze}` });

        const evaluationResponse = await openai.chat.completions.create({
          model: 'llama-3.3-70b-versatile',
          messages: [
            ...session.history,
            { 
              role: 'system', 
              content: 'Evaluate the response above. Return a JSON object with "score" (0-100) and "feedback" (max 2 sentences). Example: {"score": 85, "feedback": "Great explanation."}' 
            }
          ],
          response_format: { type: "json_object" }
        });

        const evaluation = JSON.parse(evaluationResponse.choices[0].message.content);
        
        io.to(`interview_${interviewId}`).emit('response_received', {
          score: evaluation.score,
          feedback: evaluation.feedback,
          transcription: textToAnalyze,
          isFinal: session.questionCount >= session.maxQuestions
        });

        console.log(`✓ Analysis complete for Q#${session.questionCount}: Score ${evaluation.score}`);
        
        if (session.questionCount >= session.maxQuestions) {
          console.log(`Interview ${interviewId} finished.`);
          sessions.delete(interviewId);
        }
      } catch (error) {
        console.error('❌ Error analyzing response:', error);
        emitError(socket, "Failed to analyze response");
      }
    }
  });

  socket.on('disconnect', () => {
    console.log('Client disconnected:', socket.id);
  });
});

const PORT = process.env.PORT || 3000;
server.listen(PORT, '0.0.0.0', () => {
  console.log(`🚀 Server running on http://localhost:${PORT}`);
  console.log('✨ Groq AI Interviewer Ready');
});
