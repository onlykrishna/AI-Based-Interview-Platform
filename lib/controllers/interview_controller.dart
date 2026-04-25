import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_container.dart';
import 'audio_controller.dart';
import '../services/socket_service.dart';
import '../services/firebase/firestore_service.dart';
import 'home_controller.dart';
import 'auth_controller.dart';

class InterviewController extends GetxController {
  // Lazy dependencies to prevent crashes if services aren't ready yet
  SocketService get _socketService => Get.find<SocketService>();
  AudioController get _audioController => Get.find<AudioController>();
  FirestoreService get _firestoreService => Get.find<FirestoreService>();

  // Observables
  final RxBool isLoading = false.obs;
  final RxString currentQuestion = ''.obs;
  final RxInt questionNumber = 0.obs;
  final RxInt totalQuestions = 10.obs;
  final RxString interviewStatus = 'idle'.obs;
  final RxDouble interviewScore = 0.0.obs;
  final RxString statusMessage = 'Initializing...'.obs;
  final RxList<Map<String, dynamic>> responses = <Map<String, dynamic>>[].obs;
  final Rx<Map<String, dynamic>?> currentEvaluation = Rx<Map<String, dynamic>?>(null);
  String? _currentInterviewId;

  @override
  void onInit() {
    super.onInit();
    _setupSocketListeners();
  }

  @override
  void onReady() {
    super.onReady();
    // Get resumeId from arguments and start interview automatically
    final args = Get.arguments;
    if (args != null && args['resumeId'] != null) {
      startInterview(args['resumeId']);
    } else {
      statusMessage.value = 'No resume ID found. Please go back and upload.';
    }
  }

  /// Setup Socket.IO listeners for interview events
  void _setupSocketListeners() {
    _socketService.onQuestionReceived((data) {
      if (data != null) {
        _handleQuestionReceived(data);
      }
    });

    _socketService.onEvaluationReceived((data) {
      if (data != null) {
        _handleAnalysisComplete(data);
      }
    });
  }

  /// Start interview session
  Future<void> startInterview(String interviewId) async {
    try {
      isLoading.value = true;
      interviewStatus.value = 'starting';
      statusMessage.value = 'Connecting to AI Interviewer...';
      _currentInterviewId = interviewId;

      // Ensure socket is connected before proceeding
      if (!_socketService.isConnected.value) {
        _socketService.socket.connect();
        int attempts = 0;
        while (!_socketService.isConnected.value && attempts < 20) {
          await Future.delayed(const Duration(milliseconds: 250));
          attempts++;
        }
      }

      if (!_socketService.isConnected.value) {
        throw Exception('Could not connect to backend server. Check your connection.');
      }

      // Join interview via socket
      _socketService.joinInterview(interviewId);

      // Request the first question
      _socketService.requestNextQuestion();

      statusMessage.value = 'Preparing your first question...';
      print('✓ Interview started: $interviewId');
    } catch (e) {
      isLoading.value = false;
      statusMessage.value = 'Connection failed. Please check backend server.';
      Get.snackbar('Error', 'Failed to start interview: $e');
    }
  }

  /// Handle question received from server
  void _handleQuestionReceived(data) async {
    try {
      isLoading.value = false; // Stop loading
      final Map<String, dynamic> questionData = Map<String, dynamic>.from(data);
      questionNumber.value = questionData['questionNumber'] ?? 0;
      currentQuestion.value = questionData['question'] ?? '';
      totalQuestions.value = questionData['totalQuestions'] ?? 10;

      // Convert question to speech and play
      await _audioController.speakQuestion(currentQuestion.value);

      // Ready to record response
      interviewStatus.value = 'waiting_for_response';
      print('✓ Question displayed, ready for response');
    } catch (e) {
      isLoading.value = false;
      print('Error handling question: $e');
    }
  }

  /// Record and submit candidate response (Phase 4 Real-time)
  Future<void> recordAndSubmitResponse() async {
    try {
      if (_currentInterviewId == null) return;
      
      interviewStatus.value = 'recording';

      // Start real-time streaming
      final streamStarted = await _audioController.startRealTimeStreaming(_currentInterviewId!);
      if (!streamStarted) {
        Get.snackbar('Error', 'Failed to start real-time voice streaming');
        interviewStatus.value = 'waiting_for_response';
        return;
      }

      print('✓ Voice streaming active for interview: $_currentInterviewId');
    } catch (e) {
      Get.snackbar('Error', 'Error during streaming: $e');
      interviewStatus.value = 'waiting_for_response';
    }
  }

  /// Called by UI when user clicks "Stop Recording" (Phase 4)
  Future<void> finishRecordingAndAnalyze() async {
    try {
      interviewStatus.value = 'processing';

      // Stop streaming
      await _audioController.stopStreaming();

      // Tell server we are done with this answer
      if (_currentInterviewId != null) {
        _socketService.sendResponseRaw({
          'interviewId': _currentInterviewId!,
          'questionNumber': questionNumber.value,
          'action': 'finalize_response',
          'timestamp': DateTime.now().toIso8601String(),
        });
      }

      // Wait for analysis from server
      interviewStatus.value = 'analyzing';
    } catch (e) {
      Get.snackbar('Error', 'Error finalizing response: $e');
      interviewStatus.value = 'waiting_for_response';
    }
  }

  /// Handle analysis complete event
  void _handleAnalysisComplete(data) async {
    try {
      final Map<String, dynamic> evalData = Map<String, dynamic>.from(data);
      final score = evalData['score'] != null ? double.tryParse(evalData['score'].toString()) ?? 0.0 : 0.0;
      final feedback = evalData['feedback'] ?? '';
      final transcription = evalData['transcription'] ?? '';
      final isFinal = evalData['isFinal'] ?? false;

      // Store response
      responses.add({
        'questionNumber': questionNumber.value,
        'question': currentQuestion.value,
        'response': transcription,
        'score': score,
        'feedback': feedback,
      });

      // Update overall score
      _updateOverallScore(score);

      // Show feedback with premium dialog
      if (Get.context != null) {
        Get.dialog(
          Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.symmetric(horizontal: 20),
            child: GlassContainer(
              padding: const EdgeInsets.all(24),
              color: AppColors.cardBg,
              opacity: 0.9,
              borderRadius: 24,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.neonCyan.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.auto_awesome, color: AppColors.neonCyan, size: 24),
                      ),
                      const SizedBox(width: 16),
                      const Text(
                        'AI Feedback',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  
                  // Score & Evaluation Row
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.03),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white.withOpacity(0.05)),
                    ),
                    child: Row(
                      children: [
                        // Score Circle
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 70,
                              height: 70,
                              child: CircularProgressIndicator(
                                value: score / 100,
                                strokeWidth: 6,
                                backgroundColor: Colors.white.withOpacity(0.05),
                                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.neonCyan),
                              ),
                            ),
                            Text(
                              '${score.toInt()}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                score >= 80 ? 'Excellent!' : score >= 60 ? 'Good Job' : 'Keep Improving',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Performance Score',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.5),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Feedback Text
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 200),
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Text(
                        feedback,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 15,
                          height: 1.6,
                        ),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 32),
                  
                  // Action Button
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: LinearGradient(
                        colors: [
                          AppColors.neonCyan,
                          AppColors.neonCyan.withOpacity(0.8),
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.neonCyan.withOpacity(0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: () {
                        Get.back();
                        if (isFinal) {
                          finishInterview({});
                        } else {
                          requestNextQuestion();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            isFinal ? 'FINISH INTERVIEW' : 'NEXT QUESTION',
                            style: const TextStyle(
                              color: AppColors.spaceBlue,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(Icons.arrow_forward_rounded, color: AppColors.spaceBlue, size: 20),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          barrierDismissible: false,
        );
      } else {
        if (isFinal) {
          finishInterview({});
        } else {
          requestNextQuestion();
        }
      }
    } catch (e) {
      print('Error handling analysis: $e');
    }
  }

  /// Request next question from server
  void requestNextQuestion() {
    try {
      interviewStatus.value = 'waiting_for_question';
      _socketService.requestNextQuestion();
    } catch (e) {
      print('Error requesting next question: $e');
    }
  }

  /// Handle interview completion
  void finishInterview([Map<String, dynamic>? data]) async {
    try {
      interviewStatus.value = 'completed';

      if (_currentInterviewId != null) {
        // Save overall completion status and score
        await _firestoreService.updateInterview(_currentInterviewId!, {
          'status': 'completed',
          'score': interviewScore.value,
          'completedAt': FieldValue.serverTimestamp(),
        });
        
        // Save all responses to Firestore sub-collection
        for (var response in responses) {
          await _firestoreService.saveResponse(_currentInterviewId!, response);
        }
        
        // Refresh home sessions
        if (Get.isRegistered<HomeController>()) {
          Get.find<HomeController>().fetchRecentSessions();
        }

        // Simulation: Send email report
        try {
          final userId = Get.find<AuthController>().currentUser.value?.id;
          if (userId != null) {
            final userDoc = await FirebaseFirestore.instance.collection('users').doc(userId).get();
            final email = userDoc.data()?['email'] ?? 'Candidate';
            final name = userDoc.data()?['fullName'] ?? 'Candidate';
            
            print('--------------------------------------------------');
            print('📧 MOCK EMAIL REPORT SENT');
            print('To: $email');
            print('Subject: Your Interview Performance Report - AI Interviewer');
            print('Body: Hello $name,');
            print('Congratulations on completing your AI interview. Your performance has been analyzed.');
            print('Overall Score: ${interviewScore.value.toStringAsFixed(1)}%');
            print('Suggestions: We have generated a detailed report with suggestions for improvement.');
            print('Please check the app to view your full results.');
            print('--------------------------------------------------');
          }
        } catch (e) {
          print('DEBUG: Could not send mock email: $e');
        }
      }

      // Navigate to report screen
      Get.offNamed('/report', arguments: {
        'overallScore': interviewScore.value,
        'responses': responses,
      });
    } catch (e) {
      Get.snackbar('Error', 'Failed to complete interview: $e');
    }
  }

  /// Handle errors from server
  void _handleError(Map<String, dynamic> data) {
    final errorMsg = data['message'] ?? 'Unknown error';
    Get.snackbar('Interview Error', errorMsg);
    interviewStatus.value = 'error';
  }

  /// Update overall interview score
  void _updateOverallScore(double responseScore) {
    final totalResponses = responses.length;
    if (totalResponses == 0) return;
    final currentTotal = interviewScore.value * (totalResponses - 1);
    interviewScore.value = (currentTotal + responseScore) / totalResponses;
  }

  @override
  void onClose() {
    _audioController.stopAllAudio();
    super.onClose();
  }
}
