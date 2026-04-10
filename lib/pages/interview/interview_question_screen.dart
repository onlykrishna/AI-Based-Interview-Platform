import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/interview_controller.dart';
import '../../controllers/audio_controller.dart';
import '../../widgets/custom/audio_waveform_widget.dart';

class InterviewQuestionScreen extends StatelessWidget {
  const InterviewQuestionScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final interviewController = Get.find<InterviewController>();
    final audioController = Get.find<AudioController>();

    return Scaffold(
      appBar: AppBar(
        title: Obx(() {
          final current = interviewController.questionNumber.value;
          final total = interviewController.totalQuestions.value;
          return Text('Question $current/$total');
        }),
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Obx(() {
            final status = interviewController.interviewStatus.value;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Question Display
                if (interviewController.currentQuestion.isNotEmpty)
                  _buildQuestionSection(interviewController),
                const SizedBox(height: 32),

                // Audio Recording Section
                if (status == 'waiting_for_response' || status == 'recording')
                  _buildRecordingSection(interviewController, audioController),

                // Processing State
                if (status == 'processing') _buildProcessingSection(),

                // Analyzing State
                if (status == 'analyzing') _buildAnalyzingSection(),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _buildQuestionSection(InterviewController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Interview Question',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF028090).withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF028090)),
          ),
          child: Text(
            controller.currentQuestion.value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
              height: 1.6,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRecordingSection(
    InterviewController interviewController,
    AudioController audioController,
  ) {
    return Column(
      children: [
        // Waveform
        AudioWaveformWidget(
          recordingDuration: audioController.recordingService.recordingDuration,
          audioLevel: audioController.audioLevel,
          isRecording: audioController.recordingService.isRecording.value,
        ),
        const SizedBox(height: 32),

        // Recording Button
        if (!audioController.recordingService.isRecording.value)
          ElevatedButton.icon(
            onPressed: () {
              interviewController.recordAndSubmitResponse();
            },
            icon: const Icon(Icons.mic),
            label: const Text('Start Recording'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF028090),
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            ),
          )
        else
          Column(
            children: [
              ElevatedButton.icon(
                onPressed: () {
                  interviewController.finishRecordingAndAnalyze();
                },
                icon: const Icon(Icons.stop),
                label: const Text('Stop & Submit'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                ),
              ),
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: () {
                  audioController.recordingService.cancelRecording();
                  interviewController.interviewStatus.value = 'waiting_for_response';
                },
                icon: const Icon(Icons.close),
                label: const Text('Cancel'),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildProcessingSection() {
    return Column(
      children: [
        const CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF028090)),
        ),
        const SizedBox(height: 16),
        const Text(
          'Processing your response...',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildAnalyzingSection() {
    return Column(
      children: [
        const CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF028090)),
        ),
        const SizedBox(height: 16),
        const Text(
          'Analyzing your answer...',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
