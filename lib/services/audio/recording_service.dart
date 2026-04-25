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
  final RxDouble audioLevel = 0.0.obs;

  late Timer _durationTimer;
  late Timer _amplitudeTimer;
  StreamSubscription<List<int>>? _audioSubscription;

  // Stream controller for audio chunks to be consumed by other services
  final _chunkController = StreamController<List<int>>.broadcast();
  Stream<List<int>> get audioChunkStream => _chunkController.stream;

  /// Start recording audio to a file (Legacy/Hybrid)
  Future<bool> startRecording() async {
    try {
      final status = await Permission.microphone.request();
      if (!status.isGranted) {
        errorMessage.value = 'Microphone permission denied';
        return false;
      }

      final tempDir = await getTemporaryDirectory();
      final fileName = 'response_${DateTime.now().millisecondsSinceEpoch}.wav';
      final filePath = '${tempDir.path}/$fileName';

      await _audioRecorder.start(
        const RecordConfig(
          encoder: AudioEncoder.wav,
          bitRate: 128000,
          sampleRate: 16000,
        ),
        path: filePath,
      );

      _startCommonRecordingTasks(filePath);
      return true;
    } catch (e) {
      errorMessage.value = 'Failed to start recording: $e';
      isRecording.value = false;
      return false;
    }
  }

  /// Start streaming audio in real-time (Phase 4 WebSocket Flow)
  Future<bool> startStreaming() async {
    try {
      final status = await Permission.microphone.request();
      if (!status.isGranted) {
        errorMessage.value = 'Microphone permission denied';
        return false;
      }

      // Start stream from recorder
      final stream = await _audioRecorder.startStream(
        const RecordConfig(
          encoder: AudioEncoder.pcm16bits, // Best for streaming/STT
          sampleRate: 16000,
          numChannels: 1,
        ),
      );

      _audioSubscription = stream.listen((chunk) {
        _chunkController.add(chunk);
      });

      _startCommonRecordingTasks('');
      print('✓ Real-time audio streaming started');
      return true;
    } catch (e) {
      errorMessage.value = 'Failed to start streaming: $e';
      isRecording.value = false;
      print('Streaming Start Error: $e');
      return false;
    }
  }

  void _startCommonRecordingTasks(String path) {
    recordingPath.value = path;
    recordingDuration.value = 0;
    isRecording.value = true;
    errorMessage.value = '';

    // Start duration timer
    _durationTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (isRecording.value) {
        recordingDuration.value++;
      }
    });

    // Start amplitude polling for UI visualizer
    _amplitudeTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) async {
      if (isRecording.value) {
        final amp = await _audioRecorder.getAmplitude();
        // Convert dB to 0.0 - 1.0 range (approximate)
        // dB is usually -160 to 0. We'll map -40 to 0 to 0 to 1
        double level = (amp.current + 40) / 40;
        audioLevel.value = level.clamp(0.0, 1.0);
      }
    });
  }

  /// Stop recording/streaming
  Future<String?> stopRecording() async {
    try {
      if (_durationTimer.isActive) _durationTimer.cancel();
      if (_amplitudeTimer.isActive) _amplitudeTimer.cancel();
      await _audioSubscription?.cancel();
      
      final path = await _audioRecorder.stop();
      isRecording.value = false;
      audioLevel.value = 0.0;

      return path;
    } catch (e) {
      errorMessage.value = 'Failed to stop: $e';
      isRecording.value = false;
      return null;
    }
  }

  /// Cancel recording without saving
  Future<void> cancelRecording() async {
    try {
      if (_durationTimer.isActive) _durationTimer.cancel();
      if (_amplitudeTimer.isActive) _amplitudeTimer.cancel();
      await _audioSubscription?.cancel();
      await _audioRecorder.stop();
      
      if (recordingPath.value.isNotEmpty) {
        final file = File(recordingPath.value);
        if (await file.exists()) await file.delete();
      }

      isRecording.value = false;
      recordingPath.value = '';
      recordingDuration.value = 0;
      audioLevel.value = 0.0;
    } catch (e) {
      print('Cancel Error: $e');
    }
  }

  String getFormattedDuration() {
    final minutes = recordingDuration.value ~/ 60;
    final seconds = recordingDuration.value % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  void onClose() {
    _audioRecorder.dispose();
    _durationTimer.cancel();
    _amplitudeTimer.cancel();
    _audioSubscription?.cancel();
    _chunkController.close();
    super.onClose();
  }
}
