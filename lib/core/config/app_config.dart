/// App configuration — mobile app sirf API se data fetch karti hai.
class AppConfig {
  static const String appName = 'FYP LMS';
  static const String universityName = 'University Portal';

  /// `true` = mock data (API ki zaroorat nahi). `false` = real API se data.
  static const bool useMockData = bool.fromEnvironment(
    'USE_MOCK',
    defaultValue: true,
  );

  /// Apni API ka base URL — usually `/api` ke saath end ho.
  ///
  /// Examples:
  /// - Production: `https://your-server.com/api`
  /// - Emulator:     `http://10.0.2.2:3000/api`
  /// - Phone (USB):  `http://192.168.x.x:3000/api` (PC ka LAN IP)
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://your-api-url.com/api',
  );

  static const String jwtStorageKey = 'student_jwt';
  static const int apiTimeoutSeconds = 15;

  /// Mock mode demo login
  static const String demoEmail = 'student@university.edu';
  static const String demoPassword = 'password123';
}
