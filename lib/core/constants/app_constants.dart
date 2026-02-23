import 'package:flutter/foundation.dart' show kIsWeb;

class AppConstants {
  // App Info
  static const String appName = 'EconomizaBR';
  static const String appTagline = 'Seu analista inteligente de supermercado';
  static const String appSlogan = 'Liste, compare e economize';

  // API base URL — configure via --dart-define=API_BASE_URL=https://api.economizabr.com/api/v1
  // Default: emulador local (dev). Em produção, passe a URL HTTPS via dart-define.
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000/api/v1',
  );

  /// URL da API conforme a plataforma.
  /// Produção: defina API_BASE_URL via --dart-define.
  /// Dev: localhost (web) / 10.0.2.2 (emulador Android).
  static String get apiBaseUrl {
    const envUrl = String.fromEnvironment('API_BASE_URL', defaultValue: '');
    if (envUrl.isNotEmpty) return envUrl;
    return kIsWeb ? 'http://localhost:8000/api/v1' : 'http://10.0.2.2:8000/api/v1';
  }
  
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
