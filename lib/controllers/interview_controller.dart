import 'package:get/get.dart';
import 'audio_controller.dart';
import '../services/socket_service.dart';
import '../services/firebase/firestore_service.dart';
import 'package:flutter/material.dart';

class InterviewController extends GetxController {
  final SocketService _socketService = Get.find<SocketService>();
  final AudioController _audioController = Get.find<AudioController>();
  final FirestoreService _firestoreService = Get.find<FirestoreService>();

  // Observables
  final RxBool isLoading = false.obs;
  final RxString currentQuestion = ''.obs;
  final RxInt questionNumber = 0.obs;
  final RxInt totalQuestions = 10.obs;
  final RxString interviewStatus = 'idle'.obs;
  final RxDouble interviewScore = 0.0.obs;
  final RxList<Map<String, dynamic>> responses = <Map<String, dynamic>>[].obs;
  String? _currentInterviewId;

  @override
  void onInit() {
    super.onInit();
    _setupSocketListeners();
  }

  /// Setup Socket.IO listeners for interview events
  void _setupSocketListeners() {
    // In actual implementation, `onQuestionReceived` and `onEvaluationReceived` should map back to similar behavior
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
    
    // Stub for these listeners to match requested Phase 3F behavior if standard events fail
  }

  /// Start interview session
  Future<void> startInterview(String interviewId) async {
    try {
      isLoading.value = true;
      interviewStatus.value = 'starting';
      _currentInterviewId = interviewId;

      // Join interview via socket
      _socketService.joinInterview(interviewId);

      // Initialize audio (should be handled via Get.putAsync but init here is safe)
      // await _audioController.onInit();

      interviewStatus.value = 'waiting_for_question';
      isLoading.value = false;

      print('✓ Interview started: $interviewId');
    } catch (e) {
      isLoading.value = false;
      Get.snackbar('Error', 'Failed to start interview: $e');
    }
  }

  /// Handle question received from server
  void _handleQuestionReceived(Map<String, dynamic> data) async {
    try {
      questionNumber.value = data['questionNumber'] ?? 0;
      currentQuestion.value = data['question'] ?? '';

      // Convert question to speech and play
      await _audioController.speakQuestion(currentQuestion.value);

      // Ready to record response
      interviewStatus.value = 'waiting_for_response';
      print('✓ Question displayed, ready for response');
    } catch (e) {
      print('Error handling question: $e');
    }
  }

  /// Record and submit candidate response
  Future<void> recordAndSubmitResponse() async {
    try {
      interviewStatus.value = 'recording';

      // Start recording
      final recordStarted = await _audioController.startRecordingResponse();
      if (!recordStarted) {
        Get.snackbar('Error', 'Failed to start recording');
        interviewStatus.value = 'waiting_for_response';
        return;
      }

      // Show recording UI handled by binding to audioController implicitly
    } catch (e) {
      Get.snackbar('Error', 'Error during recording: $e');
      interviewStatus.value = 'waiting_for_response';
    }
  }

  /// Called by UI when user clicks "Stop Recording"
  Future<void> finishRecordingAndAnalyze() async {
    try {
      interviewStatus.value = 'processing';

      // Stop recording and transcribe
      final transcript = await _audioController.stopAndTranscribeResponse();

      if (transcript == null || transcript.isEmpty) {
        Get.snackbar('Error', 'Failed to transcribe response');
        interviewStatus.value = 'waiting_for_response';
        return;
      }

      print('✓ Transcription: $transcript');

      if (_currentInterviewId != null) {
        // Send response to server for analysis
        _socketService.sendResponseRaw({
          'interviewId': _currentInterviewId!,
          'questionNumber': questionNumber.value,
          'response': transcript,
          'timestamp': DateTime.now().toIso8601String(),
        });
      }

      // Wait for analysis from server
      interviewStatus.value = 'analyzing';
    } catch (e) {
      Get.snackbar('Error', 'Error processing response: $e');
      interviewStatus.value = 'waiting_for_response';
    }
  }

  /// Handle analysis complete event
  void _handleAnalysisComplete(Map<String, dynamic> data) async {
    try {
      final score = data['score'] != null ? double.tryParse(data['score'].toString()) ?? 0.0 : 0.0;
      final feedback = data['feedback'] ?? '';

      // Store response
      responses.add({
        'questionNumber': questionNumber.value,
        'question': currentQuestion.value,
        'response': _audioController.transcribedText.value,
        'score': score,
        'feedback': feedback,
      });

      // Update overall score
      _updateOverallScore(score);

      // Show feedback
      if (Get.context != null) {
        showDialog(
          context: Get.context!,
          builder: (context) => AlertDialog(
            title: const Text('Response Evaluated'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Score: ${score.toStringAsFixed(1)}/100'),
                const SizedBox(height: 12),
                Text('Feedback: $feedback'),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  _requestNextQuestion();
                },
                child: const Text('Next Question'),
              ),
            ],
          ),
        );
      } else {
        _requestNextQuestion();
      }
    } catch (e) {
      print('Error handling analysis: $e');
    }
  }

  /// Request next question from server
  void _requestNextQuestion() {
    try {
      interviewStatus.value = 'waiting_for_question';
      _socketService.requestNextQuestion();
    } catch (e) {
      print('Error requesting next question: $e');
    }
  }

  /// Handle interview completion
  void _handleInterviewComplete(Map<String, dynamic> data) async {
    try {
      interviewStatus.value = 'completed';

      /*if (_currentInterviewId != null) {
        // Save all responses to Firestore
        await _firestoreService.saveResponses(
          _currentInterviewId!,
          responses,
        );
      }*/

      // Navigate to report screen
      Get.offNamed('/report', arguments: {
        'score': interviewScore.value,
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
