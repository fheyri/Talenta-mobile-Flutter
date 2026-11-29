import 'package:flutter_test/flutter_test.dart';

import 'package:talenta_mobile/models/app_user.dart';
import 'package:talenta_mobile/providers/auth_provider.dart';
import 'package:talenta_mobile/services/api_exception.dart';
import 'package:talenta_mobile/services/auth_service.dart';
import 'package:talenta_mobile/services/token_storage.dart';

class _MemoryTokenStorage extends TokenStorage {
  String? _token;
  AppUser? _user;
  final Map<int, int> _balances = {};
  final Map<int, bool> _skipped = {};

  _MemoryTokenStorage({String? initialToken, AppUser? initialUser})
      : _token = initialToken,
        _user = initialUser;

  @override
  Future<String?> read() async => _token;

  @override
  Future<void> write(String token) async {
    _token = token;
  }

  @override
  Future<void> clear() async {
    _token = null;
    _user = null;
  }

  @override
  Future<AppUser?> readUser() async => _user;

  @override
  Future<void> writeUser(AppUser user) async {
    _user = user;
  }

  @override
  Future<int?> readTokenBalance(int userId) async => _balances[userId];

  @override
  Future<void> writeTokenBalance(int userId, int balance) async {
    _balances[userId] = balance;
  }

  @override
  Future<bool> readProfileSetupSkipped(int userId) async =>
      _skipped[userId] ?? false;

  @override
  Future<void> writeProfileSetupSkipped(int userId, bool skipped) async {
    _skipped[userId] = skipped;
  }
}

class _StubAuthService extends AuthService {
  LoginResult? loginResult;
  AppUser? meResult;
  ApiException? meError;

  @override
  Future<LoginResult> login({
    required String email,
    required String password,
    String deviceName = 'mobile',
  }) async {
    return loginResult!;
  }

  @override
  Future<AppUser> me(String token) async {
    if (meError != null) throw meError!;
    return meResult!;
  }

  @override
  Future<void> logout(String token) async {}
}

void main() {
  const sampleUser = AppUser(
    id: 7,
    name: 'Fachri Ahmad',
    email: 'fachri@smkn1.sch.id',
    role: 'siswa',
    isProfileComplete: false,
    tokenBalance: 10,
    jurusan: 'SIJA',
  );

  test('AppUser JSON serialization round-trips profile fields', () {
    final roundTripped = AppUser.fromJson(sampleUser.toJson());
    expect(roundTripped.id, 7);
    expect(roundTripped.name, 'Fachri Ahmad');
    expect(roundTripped.email, 'fachri@smkn1.sch.id');
    expect(roundTripped.role, 'siswa');
    expect(roundTripped.tokenBalance, 10);
    expect(roundTripped.jurusan, 'SIJA');
  });

  test('login persists token & user; reopening app offline keeps account and token', () async {
    final storage = _MemoryTokenStorage();
    final service = _StubAuthService()
      ..loginResult = const LoginResult(token: 'tok-123', user: sampleUser);

    final firstSession = AuthProvider(service, storage);
    await firstSession.login('fachri@smkn1.sch.id', 'secret123');
    expect(firstSession.status, AuthStatus.authenticated);
    expect(await storage.read(), 'tok-123');
    expect((await storage.readUser())?.email, 'fachri@smkn1.sch.id');

    // Simulasikan tutup app dan buka kembali saat server tidak terjangkau
    service.meError = const ApiException('Timeout', null);
    final reopened = AuthProvider(service, storage);
    await reopened.bootstrap();

    expect(reopened.status, AuthStatus.offline);
    expect(reopened.token, 'tok-123');
    expect(reopened.user?.name, 'Fachri Ahmad');

    reopened.continueOfflineSession();
    expect(reopened.status, AuthStatus.authenticated);
  });

  test('bootstrap clears session only when server rejects token with 401', () async {
    final storage = _MemoryTokenStorage(initialToken: 'expired-tok', initialUser: sampleUser);
    final service = _StubAuthService()
      ..meError = const ApiException('Unauthenticated', 401);

    final auth = AuthProvider(service, storage);
    await auth.bootstrap();

    expect(auth.status, AuthStatus.unauthenticated);
    expect(auth.token, isNull);
    expect(auth.user, isNull);
    expect(await storage.read(), isNull);
  });

  test('token balance updates and profile skip persist offline and sync from server', () async {
    final storage = _MemoryTokenStorage(initialToken: 'tok-123', initialUser: sampleUser);
    final service = _StubAuthService()..meResult = sampleUser;

    final auth = AuthProvider(service, storage);
    await auth.bootstrap();
    await auth.updateTokenBalance(28);
    await auth.markProfileSetupSkipped();

    // Saat offline, saldo lokal terakhir (28) dipertahankan
    service.meError = const ApiException('Offline', null);
    final reopenedOffline = AuthProvider(service, storage);
    await reopenedOffline.bootstrap();
    expect(reopenedOffline.user?.tokenBalance, 28);
    expect(reopenedOffline.user?.isProfileComplete, isTrue);

    // Saat online kembali, saldo otoritatif dari server (mis. berkurang jadi 7) tersinkron
    service.meError = null;
    service.meResult = sampleUser.copyWith(tokenBalance: 7);
    final reopenedOnline = AuthProvider(service, storage);
    await reopenedOnline.bootstrap();
    expect(reopenedOnline.user?.tokenBalance, 7);
    expect(reopenedOnline.user?.isProfileComplete, isTrue);
  });
}

