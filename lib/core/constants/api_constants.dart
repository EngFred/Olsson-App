class ApiConstants {
  // Live Render Production API
  static const String baseUrl = 'https://olsson-api.onrender.com/api/v1';

  // Fallback / local development IP if testing on emulator
  static const String localBaseUrl = 'http://10.0.2.2:8000/api/v1';

  static const String chatEndpoint = '/chat';
  static const String verifyEndpoint = '/chat/verify';
  static const String retryEndpoint = '/chat/retry';
  static const String sessionsEndpoint = '/sessions';
  static const String healthEndpoint = '/health';

  static const int connectTimeoutSeconds = 30;
  static const int receiveTimeoutSeconds = 90;
}
