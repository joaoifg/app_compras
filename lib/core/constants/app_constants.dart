class AppConstants {
  // App Info
  static const String appName = 'EconomizaBR';
  static const String appTagline = 'Seu analista inteligente de supermercado';
  
  // API
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000/api/v1', // Android emulator localhost
  );
  
  // Storage Keys
  static const String tokenKey = 'auth_token';
  static const String userIdKey = 'user_id';
  static const String userCityKey = 'user_city';
  
  // Pagination
  static const int defaultPageSize = 20;
  
  // Validation
  static const int minPasswordLength = 6;
  static const int maxProductNameLength = 200;
  
  // Scanner
  static const Duration scannerTimeout = Duration(seconds: 30);
}
