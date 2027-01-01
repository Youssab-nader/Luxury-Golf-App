import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;

/// Centralized API & environment configuration.
///
/// Override at run/build time without touching code:
/// ```
/// flutter run --dart-define=API_BASE_URL=http://192.168.1.10:3000/api/v1
/// flutter run --dart-define=USE_MOCK_API=true
/// ```
class ApiConfig {
  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');

  /// Set `--dart-define=USE_MOCK_API=true` to run offline without Docker.
  /// Defaults to `false` so local Docker backend is used directly.
  static const bool useMockApi = bool.fromEnvironment(
    'USE_MOCK_API',
    defaultValue: false,
  );

  /// Default local Docker backend URL:
  /// - Android Emulator reaches host machine via `10.0.2.2`
  /// - iOS Simulator / Desktop / Web reach host via `localhost`
  static String get baseUrl {
    if (_envBaseUrl.trim().isNotEmpty) {
      return _envBaseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    }
    if (!kIsWeb && Platform.isAndroid) {
      return 'http://10.0.2.2:3000/api/v1';
    }
    return 'http://localhost:3000/api/v1';
  }

  static const Duration timeout = Duration(seconds: 15);

  static String imageUrl(String imageId) {
    final cleaned = imageId.trim();
    if (cleaned.startsWith('http://') || cleaned.startsWith('https://')) {
      return cleaned;
    }
    return '$baseUrl/image/$cleaned';
  }
}
