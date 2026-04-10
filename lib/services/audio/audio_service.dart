import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:permission_handler/permission_handler.dart';
import 'dart:async';
import 'package:get/get.dart';

class AudioService {
  final stt.SpeechToText _speechToText = stt.SpeechToText();
  
  // Status streams
  final RxBool isListening = false.obs;
  final RxString recognizedText = ''.obs;
  final RxDouble confidenceScore = 0.0.obs;
  final RxList<String> partialResults = <String>[].obs;
  final RxString errorMessage = ''.obs;
  
  Future<void> onInit() async {
    await _initializeSTT();
  }

  /// Initialize Speech-to-Text
  Future<bool> _initializeSTT() async {
    try {
      final available = await _speechToText.initialize(
        onError: (error) {
          errorMessage.value = 'STT Error: ${error.errorMsg}';
          print('STT Error: $error');
        },
        onStatus: (status) {
          print('STT Status: $status');
          if (status == 'done' || status == 'notListening') {
            isListening.value = false;
          }
        },
        debugLogging: true,
        finalTimeout: const Duration(seconds: 3),
      );

      if (available) {
        print('✓ Speech-to-Text initialized');
        return true;
      } else {
        errorMessage.value = 'Speech recognition not available';
        return false;
      }
    } catch (e) {
      errorMessage.value = 'Failed to initialize STT: $e';
      print('STT Init Error: $e');
      return false;
    }
  }

  /// Start listening for speech
  Future<void> startListening({
    Duration timeout = const Duration(seconds: 30),
    String languageCode = 'en_US',
  }) async {
    try {
      // Check microphone permission
      final status = await Permission.microphone.request();
      if (!status.isGranted) {
        errorMessage.value = 'Microphone permission denied';
        return;
      }

      // Ensure STT is initialized
      if (!_speechToText.isAvailable) {
        await _initializeSTT();
      }

      // Clear previous results
      recognizedText.value = '';
      partialResults.clear();
      confidenceScore.value = 0.0;
      errorMessage.value = '';
      isListening.value = true;

      // Start listening
      await _speechToText.listen(
        onResult: (result) {
          // Update with recognized words
          recognizedText.value = result.recognizedWords;
          confidenceScore.value = result.confidence;

          // Store partial results for streaming
          if (result.hasConfidenceRating) {
            partialResults.add(result.recognizedWords);
          }

          print('Recognized: ${result.recognizedWords} (${result.confidence})');
        },
        listenFor: timeout,
        pauseFor: const Duration(seconds: 5),
        localeId: languageCode,
        onSoundLevelChange: (level) {
          // Can be used for audio level visualization
          print('Sound level: $level');
        },
        cancelOnError: true,
        partialResults: true,
      );

      print('✓ Listening started');
    } catch (e) {
      errorMessage.value = 'Failed to start listening: $e';
      isListening.value = false;
      print('Listening Error: $e');
    }
  }

  /// Stop listening and return final result
  Future<String> stopListening() async {
    try {
      await _speechToText.stop();
      isListening.value = false;
      
      final finalResult = recognizedText.value;
      print('✓ Listening stopped. Final: $finalResult');
      
      return finalResult;
    } catch (e) {
      errorMessage.value = 'Failed to stop listening: $e';
      print('Stop Listening Error: $e');
      return recognizedText.value;
    }
  }

  /// Cancel listening without returning result
  Future<void> cancelListening() async {
    try {
      await _speechToText.cancel();
      isListening.value = false;
      recognizedText.value = '';
      partialResults.clear();
      print('✓ Listening cancelled');
    } catch (e) {
      errorMessage.value = 'Failed to cancel: $e';
      print('Cancel Error: $e');
    }
  }

  /// Get available locales
  Future<List<String>> getAvailableLocales() async {
    try {
      final locales = await _speechToText.locales();
      return locales.map((locale) => locale.localeId).toList();
    } catch (e) {
      print('Error getting locales: $e');
      return ['en_US'];
    }
  }

  /// Check if currently listening
  bool get isCurrentlyListening => _speechToText.isListening;

  /// Check if STT is available
  bool get isSTTAvailable => _speechToText.isAvailable;

  void onClose() {
    _speechToText.cancel();
  }
}
