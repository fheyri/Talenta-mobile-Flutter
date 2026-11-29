import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

import '../services/token_storage.dart';

class AppConfig {
  /// Bisa diganti tanpa mengubah kode:
  /// flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8000/api/v1
  static const String _override = String.fromEnvironment('API_BASE_URL');
  static String? _runtimeOverride;

  static Future<void> init(TokenStorage storage) async {
    final saved = await storage.readApiBaseUrl();
    if (saved != null && saved.isNotEmpty) {
      _runtimeOverride = normalizeBaseUrl(saved);
    }
  }

  static Future<void> setCustomBaseUrl(
    String? input,
    TokenStorage storage,
  ) async {
    final trimmed = (input ?? '').trim();
    if (trimmed.isEmpty) {
      _runtimeOverride = null;
      await storage.clearApiBaseUrl();
      return;
    }
    final normalized = normalizeBaseUrl(trimmed);
    _runtimeOverride = normalized;
    await storage.writeApiBaseUrl(normalized);
  }

  /// Menerima input berupa IP saja (mis. "192.168.137.1"), IP:port, atau URL penuh.
  static String normalizeBaseUrl(String raw) {
    var value = raw.trim();
    if (!value.startsWith('http://') && !value.startsWith('https://')) {
      value = 'http://$value';
    }
    while (value.endsWith('/')) {
      value = value.substring(0, value.length - 1);
    }
    final parsed = Uri.tryParse(value);
    if (parsed != null && parsed.host.isNotEmpty) {
      final hasPort = parsed.hasPort;
      final path = parsed.path;
      if (!hasPort && (path.isEmpty || path == '/')) {
        return '${parsed.scheme}://${parsed.host}:8000/api/v1';
      }
      if (path.isEmpty || path == '/') {
        return '${parsed.scheme}://${parsed.host}:${parsed.port}/api/v1';
      }
    }
    if (!value.endsWith('/api/v1')) {
      return '$value/api/v1';
    }
    return value;
  }

  static String get defaultBaseUrl {
    if (_override.isNotEmpty) return _override;
    if (kIsWeb) {
      final host = Uri.base.host;
      if (host.isNotEmpty && host != 'localhost' && host != '127.0.0.1') {
        return 'http://$host:8000/api/v1';
      }
      return 'http://127.0.0.1:8000/api/v1';
    }
    // Emulator Android memakai 10.0.2.2 untuk mengakses localhost komputer.
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/api/v1';
    }
    return 'http://127.0.0.1:8000/api/v1';
  }

  static String get baseUrl => _runtimeOverride ?? defaultBaseUrl;

  static bool get hasCustomUrl =>
      _runtimeOverride != null && _runtimeOverride!.isNotEmpty;

  static const Duration timeout = Duration(seconds: 15);
}
