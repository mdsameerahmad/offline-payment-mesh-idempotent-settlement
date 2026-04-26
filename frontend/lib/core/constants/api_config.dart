import 'package:flutter/foundation.dart';

class ApiConfig {
  static const String _definedBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );

  static String get baseUrl {
    if (_definedBaseUrl.isNotEmpty) {
      return _definedBaseUrl;
    }
    if (kIsWeb) {
      return 'http://localhost:8080';
    }
    return 'http://10.0.2.2:8080';
  }

  static String get webSocketUrl {
    String httpUrl = baseUrl;
    if (httpUrl.startsWith('https')) {
      return '${httpUrl.replaceFirst('https', 'wss')}/ws';
    }
    return '${httpUrl.replaceFirst('http', 'ws')}/ws';
  }
}
