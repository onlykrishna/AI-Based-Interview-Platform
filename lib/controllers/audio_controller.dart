import 'package:get/get.dart';
import '../services/audio/audio_service.dart';
import '../services/audio/tts_service.dart';
import '../services/audio/recording_service.dart';
import '../services/firebase/storage_service.dart';
import '../services/socket_service.dart';
import 'dart:io';

class AudioController extends GetxController {
  late AudioService audioService;
  late TTSService ttsService;
  late RecordingService recordingService;
  final StorageService _storageService = Get.find<StorageService>();

  // Observables
  final RxBool isProcessing = false.obs;
  final RxString currentAudioStatus = 'idle'.obs; // idle, speaking, recording, processing
  final RxDouble audioLevel = 0.0.obs;
  final RxString transcribedText = ''.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _initializeServices();
  }

  /// Initialize all audio services
  Future<void> _initializeServices() async {
    try {
      // Initialize AudioService (STT)
      audioService = AudioService();
      await audioService.onInit();

      // Initialize TTS Service
      ttsService = TTSService();
      ttsService.onInit();

      // Initialize Recording Service
      recordingService = RecordingService();

      print('✓ All audio services initialized');
    } catch (e) {
      errorMessage.value = 'Failed to initialize audio services: $e';
      print('Audio Init Error: $e');
    }
  }

  /// Speak a question (AI to candidate)
  Future<void> speakQuestion(String question) async {
    try {
      currentAudioStatus.value = 'speaking';
      errorMessage.value = '';

      await ttsService.speakText(question);

      currentAudioStatus.value = 'idle';
      print('✓ Question spoken');
    } catch (e) {
      errorMessage.value = 'Failed to speak question: $e';
      currentAudioStatus.value = 'idle';
      print('Speak Error: $e');
    }
  }

  /// Record candidate response
  Future<bool> startRecordingResponse() async {
    try {
      currentAudioStatus.value = 'recording';
      errorMessage.value = '';

      final success = await recordingService.startRecording();
      if (!success) {
        currentAudioStatus.value = 'idle';
        return false;
      }

      print('✓ Response recording started');
      return true;
    } catch (e) {
      errorMessage.value = 'Failed to start recording: $e';
      currentAudioStatus.value = 'idle';
      print('Record Start Error: $e');
      return false;
    }
  }

  /// Stop recording and transcribe
  Future<String?> stopAndTranscribeResponse() async {
    try {
      currentAudioStatus.value = 'processing';

      // Stop recording
      final audioPath = await recordingService.stopRecording();
      if (audioPath == null) {
        errorMessage.value = 'Failed to save recording';
        currentAudioStatus.value = 'idle';
        return null;
      }

      print('✓ Recording saved: $audioPath');

      // Transcribe using speech-to-text
      await audioService.startListening();
      await Future.delayed(const Duration(milliseconds: 500));
      final transcript = await audioService.stopListening();

      transcribedText.value = transcript;
      currentAudioStatus.value = 'idle';

      print('✓ Transcription complete: $transcript');
      return transcript;
    } catch (e) {
      errorMessage.value = 'Failed to transcribe: $e';
      currentAudioStatus.value = 'idle';
      print('Transcribe Error: $e');
      return null;
    }
  }

  /// Upload recorded audio to Firebase Storage
  Future<String?> uploadRecordedAudio(
    File audioFile,
    String interviewId,
    int questionNumber,
  ) async {
    /*try {
      isProcessing.value = true;

      // Note: uploadAudioResponse method needs to be added to StorageService logic if needed later
      final url = await _storageService.uploadAudioResponse(
        audioFile,
        interviewId,
        questionNumber,
      );

      isProcessing.value = false;
      print('✓ Audio uploaded: $url');
      return url;
    } catch (e) {
      errorMessage.value = 'Failed to upload audio: $e';
      isProcessing.value = false;
      print('Upload Error: $e');
      return null;
    }*/
    return null; // Stub for now
  }

  /// Start real-time voice streaming (Phase 4)
  Future<bool> startRealTimeStreaming(String interviewId) async {
    try {
      currentAudioStatus.value = 'recording';
      errorMessage.value = '';

      final success = await recordingService.startStreaming();
      if (!success) {
        currentAudioStatus.value = 'idle';
        return false;
      }

      // Listen to audio level for UI
      recordingService.audioLevel.listen((level) {
        audioLevel.value = level;
      });

      // Listen to chunks and emit to socket
      final socketService = Get.find<SocketService>();
      recordingService.audioChunkStream.listen((chunk) {
        if (currentAudioStatus.value == 'recording') {
          socketService.emitAudioChunk(interviewId, chunk);
        }
      });

      print('✓ Real-time streaming started and connected to socket');
      return true;
    } catch (e) {
      errorMessage.value = 'Failed to start streaming: $e';
      currentAudioStatus.value = 'idle';
      print('Streaming Start Error: $e');
      return false;
    }
  }

  /// Stop streaming
  Future<void> stopStreaming() async {
    await recordingService.stopRecording();
    currentAudioStatus.value = 'idle';
    audioLevel.value = 0.0;
  }

  /// Get formatted recording duration
  String getRecordingDuration() {
    return recordingService.getFormattedDuration();
  }

  /// Stop all audio
  Future<void> stopAllAudio() async {
    try {
      await ttsService.stopPlayback();
      await recordingService.cancelRecording();
      await audioService.cancelListening();

      currentAudioStatus.value = 'idle';
      transcribedText.value = '';
      print('✓ All audio stopped');
    } catch (e) {
      print('Stop All Error: $e');
    }
  }

  @override
  void onClose() {
    stopAllAudio();
    super.onClose();
  }
}
