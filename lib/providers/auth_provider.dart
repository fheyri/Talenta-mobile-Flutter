import 'package:flutter/foundation.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import '../models/app_user.dart';
import '../services/api_exception.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';
import '../services/token_storage.dart';

enum AuthStatus { unknown, authenticated, unauthenticated, offline }

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._service, this._storage);

  final AuthService _service;
  final TokenStorage _storage;

  AuthStatus status = AuthStatus.unknown;
  AppUser? user;
  String? _token;

  String? get token => _token;
  AuthService get service => _service;
  TokenStorage get storage => _storage;

  /// Dipanggil saat aplikasi dibuka: kalau ada token tersimpan, cek ke server.
  Future<AppUser> _mergeLocalState(AppUser base) async {
    await _storage.writeTokenBalance(base.id, base.tokenBalance);
    final skipped = await _storage.readProfileSetupSkipped(base.id);
    return base.copyWith(
      isProfileComplete: base.isProfileComplete || skipped,
    );
  }

  /// Dipanggil saat aplikasi dibuka: cek token + cache user di penyimpanan perangkat.
  Future<void> bootstrap() async {
    status = AuthStatus.unknown;
    notifyListeners();

    _token = await _storage.read();
    final cachedUser = await _storage.readUser();

    if (_token == null) {
      user = null;
      status = AuthStatus.unauthenticated;
      notifyListeners();
      return;
    }

    if (cachedUser != null) {
      final localBalance = await _storage.readTokenBalance(cachedUser.id);
      final skipped = await _storage.readProfileSetupSkipped(cachedUser.id);
      user = cachedUser.copyWith(
        tokenBalance: localBalance ?? cachedUser.tokenBalance,
        isProfileComplete: cachedUser.isProfileComplete || skipped,
      );
    }

    try {
      final fresh = await _service.me(_token!);
      user = await _mergeLocalState(fresh);
      await _storage.writeUser(user!);
      status = AuthStatus.authenticated;
      _syncFcmTokenInBackground(_token!);
    } on ApiException catch (e) {
      if (e.statusCode == 401 || e.statusCode == 403) {
        // token tidak berlaku lagi / akun dinonaktifkan
        await _clearSession();
      } else {
        // server mati atau IP berubah: pertahankan token & cache user
        status = AuthStatus.offline;
      }
    } catch (_) {
      // error tak terduga: jangan hapus token, jangan paksa login ulang
      status = AuthStatus.offline;
    }
    notifyListeners();
  }

  /// Jika server offline tetapi akun sudah tersimpan di HP, tetap izinkan masuk.
  void continueOfflineSession() {
    if (_token != null && user != null) {
      status = AuthStatus.authenticated;
      notifyListeners();
    }
  }

  /// Error (ApiException) dilempar ke pemanggil supaya bisa tampil di form.
  Future<void> login(String email, String password) async {
    final result = await _service.login(email: email, password: password);
    await _storage.write(result.token);
    _token = result.token;
    user = await _mergeLocalState(result.user);
    await _storage.writeUser(user!);
    status = AuthStatus.authenticated;
    notifyListeners();
    _syncFcmTokenInBackground(result.token);
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    final result = await _service.register(
      name: name,
      email: email,
      password: password,
      role: role,
    );
    await _storage.write(result.token);
    _token = result.token;
    user = await _mergeLocalState(result.user);
    await _storage.writeUser(user!);
    status = AuthStatus.authenticated;
    notifyListeners();
    _syncFcmTokenInBackground(result.token);
  }

  void _syncFcmTokenInBackground(String authToken) {
    try {
      FirebaseMessaging.instance.getToken().then((fcmToken) {
        if (fcmToken != null && fcmToken.isNotEmpty) {
          NotificationService.syncDeviceToken(fcmToken, userToken: authToken);
        }
      }).catchError((_) {});
    } catch (_) {}
  }

  Future<void> completeProfile(Map<String, dynamic> data) async {
    final token = _token;
    if (token == null) {
      throw const ApiException('Sesi login tidak ditemukan. Silakan masuk lagi.', 401);
    }
    final updated = await _service.completeProfile(token: token, data: data);
    user = await _mergeLocalState(updated);
    await _storage.writeUser(user!);
    notifyListeners();
  }

  Future<void> updateUserProfileLocally(Map<String, dynamic> data) async {
    final current = user;
    if (current == null) return;
    user = current.copyWith(
      name: (data['name'] as String?)?.trim().isNotEmpty == true
          ? (data['name'] as String).trim()
          : current.name,
      sekolah: data['sekolah']?.toString(),
      jurusan: data['jurusan']?.toString(),
      kelas: data['kelas']?.toString(),
      nis: data['nis']?.toString(),
      bio: data['bio']?.toString(),
      noHp: data['no_hp']?.toString(),
      email: (data['email'] as String?)?.trim().isNotEmpty == true
          ? (data['email'] as String).trim()
          : current.email,
      alamat: data['alamat']?.toString(),
      isProfileComplete: true,
    );
    await _storage.writeUser(user!);
    notifyListeners();
  }

  Future<void> markProfileSetupSkipped() async {
    final current = user;
    if (current == null) return;
    await _storage.writeProfileSetupSkipped(current.id, true);
    user = current.copyWith(isProfileComplete: true);
    await _storage.writeUser(user!);
    notifyListeners();
  }

  Future<void> updateTokenBalance(int newBalance) async {
    final current = user;
    if (current == null) return;
    final safeBalance = newBalance < 0 ? 0 : newBalance;
    await _storage.writeTokenBalance(current.id, safeBalance);
    user = current.copyWith(tokenBalance: safeBalance);
    await _storage.writeUser(user!);
    notifyListeners();
  }

  Future<void> logout() async {
    final token = _token;
    if (token != null) {
      try {
        await _service.logout(token);
      } catch (_) {
        // tetap keluar di perangkat walau server tidak terjangkau
      }
    }
    NotificationService.unsubscribeFromJobTopic();
    await _clearSession();
    notifyListeners();
  }

  Future<void> _clearSession() async {
    await _storage.clear();
    _token = null;
    user = null;
    status = AuthStatus.unauthenticated;
  }
}
