/// API Configuration for Maybe Finance Backend
class ApiConfig {
  // Base URL - Change this to your Maybe Finance server URL
  static const String baseUrl = 'https://your-maybe-server.com';

  // API Version
  static const String apiVersion = 'v1';

  // Full API Base URL
  static String get apiBaseUrl => '$baseUrl/api/$apiVersion';

  // API Endpoints
  static const String authSignup = '/auth/signup';
  static const String authLogin = '/auth/login';
  static const String authRefresh = '/auth/refresh';

  static const String accounts = '/accounts';
  static const String transactions = '/transactions';
  static const String chats = '/chats';
  static const String usage = '/usage';

  // Timeouts
  static const int connectionTimeout = 30000; // 30 seconds
  static const int receiveTimeout = 30000; // 30 seconds

  // Token refresh threshold (refresh token if expires within this time)
  static const Duration tokenRefreshThreshold = Duration(days: 5);
}
