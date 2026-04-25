import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../theme/app_colors.dart';
import '../../controllers/interview_controller.dart';
import '../../controllers/audio_controller.dart';
import '../../widgets/custom/audio_waveform_widget.dart';
import '../../widgets/glass_container.dart';
import '../../widgets/ai_orb_widget.dart';

class InterviewQuestionScreen extends StatelessWidget {
  const InterviewQuestionScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final interviewController = Get.find<InterviewController>();
    final audioController = Get.find<AudioController>();

    return Scaffold(
      backgroundColor: AppColors.background,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: const Icon(Icons.close_rounded, color: Colors.white54),
        ),
        title: Obx(() {
          final current = interviewController.questionNumber.value;
          final total = interviewController.totalQuestions.value;
          return Text(
            current == 0 ? 'SYNCHRONIZING...' : 'STAGE $current OF $total',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 3,
            ),
          );
        }),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () {}, // Info or settings
            icon: const Icon(Icons.more_vert_rounded, color: Colors.white54),
          ),
        ],
      ),
      body: Stack(
        children: [
          _buildBackgroundDecoration(),
          SafeArea(
            child: Obx(() {
              final status = interviewController.interviewStatus.value;
              final isStarting = status == 'starting' || (interviewController.isLoading.value && interviewController.currentQuestion.value.isEmpty);
              final isSpeaking = audioController.currentAudioStatus.value == 'speaking';
              final isRecording = audioController.currentAudioStatus.value == 'recording';

              if (isStarting) {
                return _buildLoadingState(interviewController.statusMessage.value);
              }

              return Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Column(
                        children: [
                          const SizedBox(height: 60),
                          AiOrbWidget(
                            isSpeaking: isSpeaking,
                            isRecording: isRecording,
                            size: 180,
                          ),
                          const SizedBox(height: 60),
                          _buildQuestionDisplay(interviewController, isSpeaking),
                          const SizedBox(height: 32),
                          if (status == 'evaluated')
                            _buildEvaluationCard(interviewController),
                        ],
                      ),
                    ),
                  ),
                  if (status != 'evaluated')
                    _buildInteractiveZone(status, interviewController, audioController),
                  const SizedBox(height: 24),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionDisplay(InterviewController controller, bool isSpeaking) {
    return Column(
      children: [
        AnimatedOpacity(
          duration: const Duration(milliseconds: 500),
          opacity: isSpeaking ? 1.0 : 0.6,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.primary.withOpacity(0.2)),
            ),
            child: Text(
              isSpeaking ? 'AI IS SPEAKING...' : 'AI ASSISTANT',
              style: const TextStyle(color: AppColors.primary, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 2),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          controller.currentQuestion.value,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: Colors.white,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildEvaluationCard(InterviewController controller) {
    final eval = controller.currentEvaluation.value;
    if (eval == null) return const SizedBox.shrink();

    final score = (eval['score'] ?? 0.0).toDouble();
    final feedback = eval['feedback'] ?? '';
    final isFinal = eval['isFinal'] ?? false;

    return GlassContainer(
      padding: const EdgeInsets.all(24),
      borderRadius: 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('PERFORMANCE ANALYSIS', style: TextStyle(color: AppColors.primary, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 2)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                child: Text('${score.round()}%', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 14)),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(feedback, style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 14, height: 1.6)),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                controller.currentEvaluation.value = null;
                if (isFinal) {
                  controller.finishInterview();
                } else {
                  controller.requestNextQuestion();
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.background,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: Text(
                isFinal ? 'FINISH SESSION' : 'CONTINUE',
                style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInteractiveZone(String status, InterviewController interviewController, AudioController audioController) {
    final isRecording = audioController.currentAudioStatus.value == 'recording';
    final isProcessing = status == 'processing' || status == 'analyzing';

    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          if (isRecording)
            AudioWaveformWidget(
              recordingDuration: audioController.recordingService.recordingDuration,
              audioLevel: audioController.audioLevel,
              isRecording: true,
            ),
          const SizedBox(height: 32),
          if (isProcessing)
            _buildProcessingIndicator(status)
          else
            _buildMicButton(isRecording, interviewController),
        ],
      ),
    );
  }

  Widget _buildProcessingIndicator(String status) {
    return Column(
      children: [
        const SizedBox(
          width: 40,
          height: 40,
          child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2),
        ),
        const SizedBox(height: 20),
        Text(
          status == 'processing' ? 'PROCESSING VOICE...' : 'ANALYZING RESPONSE...',
          style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 2),
        ),
      ],
    );
  }

  Widget _buildMicButton(bool isRecording, InterviewController controller) {
    return GestureDetector(
      onTap: () {
        if (!isRecording) {
          controller.recordAndSubmitResponse();
        } else {
          controller.finishRecordingAndAnalyze();
        }
      },
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (isRecording)
            _buildRippleEffect(),
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isRecording ? Colors.redAccent : AppColors.primary,
              boxShadow: [
                BoxShadow(
                  color: (isRecording ? Colors.redAccent : AppColors.primary).withOpacity(0.4),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Icon(
              isRecording ? Icons.stop_rounded : Icons.mic_rounded,
              color: isRecording ? Colors.white : AppColors.background,
              size: 36,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRippleEffect() {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.redAccent.withOpacity(0.2), width: 2),
      ),
    );
  }

  Widget _buildBackgroundDecoration() {
    return Stack(
      children: [
        Positioned(
          top: -100,
          left: -50,
          child: _buildGlowOrb(AppColors.primary.withOpacity(0.05), 400),
        ),
        Positioned(
          bottom: -150,
          right: -50,
          child: _buildGlowOrb(AppColors.secondary.withOpacity(0.05), 500),
        ),
      ],
    );
  }

  Widget _buildGlowOrb(Color color, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: color, blurRadius: size / 2, spreadRadius: size / 4),
        ],
      ),
    );
  }

  Widget _buildLoadingState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const AiOrbWidget(isSpeaking: false, isRecording: false, size: 120),
          const SizedBox(height: 48),
          const SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 1.5),
          ),
          const SizedBox(height: 24),
          Text(
            message.toUpperCase(),
            style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 3),
          ),
        ],
      ),
    );
  }
}
