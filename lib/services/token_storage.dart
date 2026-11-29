import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/app_user.dart';

/// Token login dan data sesi disimpan ganda di penyimpanan aman & SharedPreferences Android
/// agar user tidak diminta login ulang saat aplikasi dibuka kembali di perangkat yang sama.
class TokenStorage {
  static const _key = 'auth_token';
  static const _userKey = 'cached_user_json';
  static const _apiBaseUrlKey = 'custom_api_base_url';
  static const _lastJobIdKey = 'last_notified_job_id';
  static const _selectedLocationKey = 'selected_location';
  static const _readNotificationIdsKey = 'read_notification_ids';
  static const _channel = MethodChannel('id.talenta/prefs');

  // encryptedSharedPreferences sebagai penyimpanan utama; dilengkapi fallback
  // SharedPreferences native agar token tidak hilang saat Keystore Android bermasalah.
  final FlutterSecureStorage _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  Future<String?> _readKey(String key) async {
    try {
      final secureVal = await _storage.read(key: key);
      if (secureVal != null && secureVal.isNotEmpty) {
        return secureVal;
      }
    } catch (e) {
      debugPrint('[TokenStorage] secure read ($key) gagal: $e');
    }

    try {
      final nativeVal = await _channel.invokeMethod<String>('get', {'key': key});
      if (nativeVal != null && nativeVal.isNotEmpty) {
        return nativeVal;
      }
    } catch (_) {}

    return null;
  }

  Future<void> _writeKey(String key, String value) async {
    try {
      await _storage.write(key: key, value: value);
    } catch (e) {
      debugPrint('[TokenStorage] secure write ($key) gagal: $e');
    }

    try {
      await _channel.invokeMethod<bool>('set', {'key': key, 'value': value});
    } catch (_) {}
  }

  Future<void> _deleteKey(String key) async {
    try {
      await _storage.delete(key: key);
    } catch (e) {
      debugPrint('[TokenStorage] secure delete ($key) gagal: $e');
    }

    try {
      await _channel.invokeMethod<bool>('remove', {'key': key});
    } catch (_) {}
  }

  /// Gagal membaca penyimpanan = dianggap belum login (tidak menghapus kunci lain).
  Future<String?> read() async {
    final token = await _readKey(_key);
    return (token == null || token.trim().isEmpty) ? null : token.trim();
  }

  Future<void> write(String token) async {
    await _writeKey(_key, token.trim());
  }

  Future<void> clear() async {
    await _deleteKey(_key);
    await _deleteKey(_userKey);
  }

  Future<AppUser?> readUser() async {
    final raw = await _readKey(_userKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return AppUser.fromJson(Map<String, dynamic>.from(decoded));
      }
    } catch (e) {
      debugPrint('[TokenStorage] readUser gagal: $e');
    }
    return null;
  }

  Future<void> writeUser(AppUser user) async {
    try {
      await _writeKey(_userKey, jsonEncode(user.toJson()));
    } catch (e) {
      debugPrint('[TokenStorage] writeUser gagal: $e');
    }
  }

  Future<String?> readApiBaseUrl() async {
    final url = await _readKey(_apiBaseUrlKey);
    return (url == null || url.trim().isEmpty) ? null : url.trim();
  }

  Future<void> writeApiBaseUrl(String url) async {
    await _writeKey(_apiBaseUrlKey, url.trim());
  }

  Future<void> clearApiBaseUrl() async {
    await _deleteKey(_apiBaseUrlKey);
  }

  Future<int?> readLastSeenJobId() async {
    final raw = await _readKey(_lastJobIdKey);
    return raw == null ? null : int.tryParse(raw);
  }

  Future<void> writeLastSeenJobId(int id) async {
    await _writeKey(_lastJobIdKey, id.toString());
  }

  Future<String?> readSelectedLocation() async {
    final raw = await _readKey(_selectedLocationKey);
    return (raw == null || raw.trim().isEmpty) ? null : raw.trim();
  }

  Future<void> writeSelectedLocation(String location) async {
    await _writeKey(_selectedLocationKey, location.trim());
  }

  Future<Set<String>> readNotificationIds() async {
    final raw = await _readKey(_readNotificationIdsKey);
    if (raw == null || raw.isEmpty) return <String>{};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded.map((e) => e.toString()).toSet();
      }
    } catch (_) {}
    return <String>{};
  }

  Future<void> writeNotificationIds(Set<String> ids) async {
    try {
      await _writeKey(_readNotificationIdsKey, jsonEncode(ids.toList()));
    } catch (_) {}
  }

  Future<int?> readTokenBalance(int userId) async {
    final raw = await _readKey('token_balance_$userId');
    return raw == null ? null : int.tryParse(raw);
  }

  Future<void> writeTokenBalance(int userId, int balance) async {
    await _writeKey('token_balance_$userId', balance.toString());
  }

  Future<bool> readProfileSetupSkipped(int userId) async {
    final raw = await _readKey('profile_skipped_$userId');
    return raw == '1' || raw == 'true';
  }

  Future<void> writeProfileSetupSkipped(int userId, bool skipped) async {
    await _writeKey('profile_skipped_$userId', skipped ? '1' : '0');
  }
}
