import 'package:dio/dio.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:get/get.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'dart:typed_data';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_tts/flutter_tts.dart';

class TTSService extends GetxController {
  late FlutterSoundPlayer _soundPlayer;
  late FlutterTts _flutterTts;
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
    _initializeTts();
  }

  /// Initialize the sound player
  Future<void> _initializePlayer() async {
    try {
      _soundPlayer = FlutterSoundPlayer();
      await _soundPlayer.openPlayer();
    } catch (e) {
      print('Player Init Error: $e');
    }
  }

  /// Initialize local TTS
  Future<void> _initializeTts() async {
    try {
      _flutterTts = FlutterTts();
      await _flutterTts.setLanguage("en-US");
      await _flutterTts.setSpeechRate(0.5);
      await _flutterTts.setVolume(1.0);
      await _flutterTts.setPitch(1.0);
      
      _flutterTts.setStartHandler(() => isPlaying.value = true);
      _flutterTts.setCompletionHandler(() => isPlaying.value = false);
      _flutterTts.setErrorHandler((msg) {
        isPlaying.value = false;
        errorMessage.value = msg;
      });
    } catch (e) {
      print('Local TTS Init Error: $e');
    }
  }

  /// Convert text to speech and play
  Future<void> speakText(String text) async {
    if (text.isEmpty) return;

    try {
      isLoading.value = true;
      errorMessage.value = '';

      // Try ElevenLabs if API key is available
      if (elevenLabsApiKey.isNotEmpty) {
        try {
          final audioBytes = await _getAudioFromElevenLabs(text);
          await _playAudioBytes(audioBytes);
          isLoading.value = false;
          return;
        } catch (e) {
          print('ElevenLabs failed, falling back to local TTS: $e');
        }
      }

      // Fallback to local TTS
      await _flutterTts.speak(text);
      isLoading.value = false;
    } catch (e) {
      errorMessage.value = 'TTS Error: $e';
      isLoading.value = false;
    }
  }

  /// Get audio bytes from ElevenLabs API
  Future<Uint8List> _getAudioFromElevenLabs(String text) async {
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
        'voice_settings': {'stability': 0.5, 'similarity_boost': 0.75},
      },
    );

    if (response.statusCode == 200) {
      return response.data as Uint8List;
    } else {
      throw Exception('ElevenLabs error: ${response.statusCode}');
    }
  }

  /// Play audio bytes
  Future<void> _playAudioBytes(Uint8List audioBytes) async {
    try {
      isPlaying.value = true;
      final tempDir = await getTemporaryDirectory();
      final tempFile = File('${tempDir.path}/tts_audio.mp3');
      await tempFile.writeAsBytes(audioBytes);

      await _soundPlayer.startPlayer(
        fromURI: tempFile.path,
        codec: Codec.mp3,
        whenFinished: () {
          isPlaying.value = false;
        },
      );
    } catch (e) {
      isPlaying.value = false;
      print('Playback Error: $e');
    }
  }

  /// Stop playback
  Future<void> stopPlayback() async {
    await _soundPlayer.stopPlayer();
    await _flutterTts.stop();
    isPlaying.value = false;
  }

  @override
  void onClose() {
    _soundPlayer.closePlayer();
    _flutterTts.stop();
    super.onClose();
  }
}
