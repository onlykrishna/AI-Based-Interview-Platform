class AppConstants {
  // API URLs
  static const String backendUrl = 'https://your-backend.com';
  static const String socketUrl = 'https://your-socket-server.com';

  // API Keys
  static const String openaiApiKey = 'YOUR_OPENAI_KEY';
  static const String elevenLabsApiKey = 'YOUR_ELEVENLABS_KEY';

  // Interview Settings
  static const int totalQuestions = 10;
  static const int questionTimeLimit = 30; // seconds
  static const int initialDifficulty = 2; // 1-5

  // Timeouts
  static const int connectTimeout = 30000; // ms
  static const int receiveTimeout = 30000; // ms

  // Limits
  static const int maxResumeSize = 5242880; // 5 MB
  static const int maxAudioDuration = 30; // seconds
}
