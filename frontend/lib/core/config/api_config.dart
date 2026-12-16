import 'package:flutter/foundation.dart';

class ApiConfig {
  // Jika mengetes di HP Android asli via WiFi, isi dengan IP laptop (misal 'http://192.168.1.5:8000')
  static const String _lanOverride = '';

  static String get baseUrl {
    if (_lanOverride.isNotEmpty) return _lanOverride;
    if (kIsWeb) return 'http://127.0.0.1:8000';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000';
    }
    return 'http://127.0.0.1:8000';
  }

  static String get apiBase => '$baseUrl/api';

  static String resolvePhotoUrl(String? rawUrl) {
    if (rawUrl == null || rawUrl.isEmpty) return '';
    if (defaultTargetPlatform == TargetPlatform.android && !kIsWeb) {
      return rawUrl
          .replaceFirst('http://127.0.0.1:8000', baseUrl)
          .replaceFirst('http://localhost:8000', baseUrl);
    }
    return rawUrl;
  }
}
