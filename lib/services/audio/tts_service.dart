import 'package:dio/dio.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:get/get.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'dart:typed_data';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class TTSService extends GetxController {
  late FlutterSoundPlayer _soundPlayer;
  final Dio _dio = Dio();

  // Status observables
  final RxBool isPlaying = false.obs;
  final RxBool isLoading = false.obs;
  final RxDouble playbackProgress = 0.0.obs;
  final RxString errorMessage = ''.obs;

  // Configuration
  final String elevenLabsApiKey = dotenv.env['ELEVENLABS_API_KEY'] ?? '';
  final String voiceId = 'EXAVITQu4EMQUh5pNW9f'; // Preset voice ID
  final String baseUrl = 'https://api.elevenlabs.io/v1';

  @override
  void onInit() {
    super.onInit();
    _initializePlayer();
  }

  /// Initialize the sound player
  Future<void> _initializePlayer() async {
    try {
      _soundPlayer = FlutterSoundPlayer();
      await _soundPlayer.openPlayer();
      print('✓ Audio player initialized');
    } catch (e) {
      errorMessage.value = 'Failed to initialize audio player: $e';
      print('Player Init Error: $e');
    }
  }

  /// Convert text to speech and play
  Future<void> speakText(String text) async {
    if (text.isEmpty) {
      errorMessage.value = 'No text to speak';
      return;
    }

    try {
      isLoading.value = true;
      errorMessage.value = '';

      // Get audio bytes from ElevenLabs
      final audioBytes = await _getAudioFromElevenLabs(text);

      // Play the audio
      await _playAudioBytes(audioBytes);

      isLoading.value = false;
    } catch (e) {
      errorMessage.value = 'TTS Error: $e';
      isLoading.value = false;
      print('TTS Error: $e');
    }
  }

  /// Get audio bytes from ElevenLabs API
  Future<Uint8List> _getAudioFromElevenLabs(String text) async {
    try {
      final response = await _dio.post(
        '$baseUrl/text-to-speech/$voiceId',
        options: Options(
          headers: {
            'xi-api-key': elevenLabsApiKey,
            'Content-Type': 'application/json',
          },
          responseType: ResponseType.bytes,
        ),
        data: {
          'text': text,
          'model_id': 'eleven_monolingual_v1',
          'voice_settings': {
            'stability': 0.5,
            'similarity_boost': 0.75,
          },
        },
      );

      if (response.statusCode == 200) {
        print('✓ Audio received from ElevenLabs');
        return response.data as Uint8List;
      } else {
        throw Exception('ElevenLabs error: ${response.statusCode}');
      }
    } on DioException catch (e) {
      print('ElevenLabs API Error: ${e.message}');
      throw Exception('Failed to get audio: ${e.message}');
    }
  }

  /// Play audio bytes
  Future<void> _playAudioBytes(Uint8List audioBytes) async {
    try {
      isPlaying.value = true;

      // Save to temporary file
      final tempDir = await getTemporaryDirectory();
      final tempFile = File('${tempDir.path}/tts_audio.mp3');
      await tempFile.writeAsBytes(audioBytes);

      // Play from file
      await _soundPlayer.startPlayer(
        fromURI: tempFile.path,
        codec: Codec.mp3,
        whenFinished: () {
          isPlaying.value = false;
          playbackProgress.value = 0.0;
        },
      );

      print('✓ Audio playback started');
    } catch (e) {
      isPlaying.value = false;
      errorMessage.value = 'Playback error: $e';
      print('Playback Error: $e');
    }
  }

  /// Stop playback
  Future<void> stopPlayback() async {
    try {
      await _soundPlayer.stopPlayer();
      isPlaying.value = false;
      playbackProgress.value = 0.0;
      print('✓ Playback stopped');
    } catch (e) {
      print('Stop Error: $e');
    }
  }

  /// Pause playback
  Future<void> pausePlayback() async {
    try {
      await _soundPlayer.pausePlayer();
      print('✓ Playback paused');
    } catch (e) {
      print('Pause Error: $e');
    }
  }

  /// Resume playback
  Future<void> resumePlayback() async {
    try {
      await _soundPlayer.resumePlayer();
      print('✓ Playback resumed');
    } catch (e) {
      print('Resume Error: $e');
    }
  }

  @override
  void onClose() {
    _soundPlayer.closePlayer();
    super.onClose();
  }
}
