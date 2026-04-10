import 'package:record/record.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'dart:async';
import 'package:permission_handler/permission_handler.dart';

class RecordingService extends GetxController {
  final AudioRecorder _audioRecorder = AudioRecorder();

  // Status observables
  final RxBool isRecording = false.obs;
  final RxInt recordingDuration = 0.obs; // in seconds
  final RxString recordingPath = ''.obs;
  final RxString errorMessage = ''.obs;

  late Timer _durationTimer;

  /// Start recording audio
  Future<bool> startRecording() async {
    try {
      // Check microphone permission
      final status = await Permission.microphone.request();
      if (!status.isGranted) {
        errorMessage.value = 'Microphone permission denied';
        return false;
      }

      // Get recording path
      final tempDir = await getTemporaryDirectory();
      final fileName = 'response_${DateTime.now().millisecondsSinceEpoch}.wav';
      final filePath = '${tempDir.path}/$fileName';

      // Start recording
      await _audioRecorder.start(
        const RecordConfig(
          encoder: AudioEncoder.wav,
          bitRate: 128000,
          sampleRate: 16000, // 16kHz for speech
        ),
        path: filePath,
      );

      recordingPath.value = filePath;
      recordingDuration.value = 0;
      isRecording.value = true;
      errorMessage.value = '';

      // Start duration timer
      _durationTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (isRecording.value) {
          recordingDuration.value++;
        }
      });

      print('✓ Recording started: $filePath');
      return true;
    } catch (e) {
      errorMessage.value = 'Failed to start recording: $e';
      isRecording.value = false;
      print('Recording Start Error: $e');
      return false;
    }
  }

  /// Stop recording and return file path
  Future<String?> stopRecording() async {
    try {
      if (_durationTimer.isActive) _durationTimer.cancel();
      
      final path = await _audioRecorder.stop();
      isRecording.value = false;

      if (path != null) {
        print('✓ Recording stopped: $path');
        return path;
      }
      return null;
    } catch (e) {
      errorMessage.value = 'Failed to stop recording: $e';
      isRecording.value = false;
      print('Recording Stop Error: $e');
      return null;
    }
  }

  /// Cancel recording without saving
  Future<void> cancelRecording() async {
    try {
      if (_durationTimer.isActive) _durationTimer.cancel();
      await _audioRecorder.stop();
      
      // Delete the file
      if (recordingPath.value.isNotEmpty) {
        final file = File(recordingPath.value);
        if (await file.exists()) {
          await file.delete();
        }
      }

      isRecording.value = false;
      recordingPath.value = '';
      recordingDuration.value = 0;
      print('✓ Recording cancelled');
    } catch (e) {
      print('Cancel Error: $e');
    }
  }

  /// Get recording duration in formatted string
  String getFormattedDuration() {
    final minutes = recordingDuration.value ~/ 60;
    final seconds = recordingDuration.value % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  void onClose() {
    _audioRecorder.dispose();
    if (_durationTimer.isActive) {
      _durationTimer.cancel();
    }
    super.onClose();
  }
}
