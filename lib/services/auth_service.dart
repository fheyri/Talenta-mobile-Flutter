import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/app_config.dart';
import '../models/app_user.dart';
import '../models/company_model.dart';
import '../models/lowongan_model.dart';
import '../models/psikotes_module_model.dart';
import 'api_exception.dart';

class LoginResult {
  final String token;
  final AppUser user;
  const LoginResult({required this.token, required this.user});
}

class AuthService {
  // Accept: application/json wajib, kalau tidak Laravel mengarahkan (redirect)
  // saat validasi gagal, bukan mengirim JSON.
  Map<String, String> _headers({String? token}) => {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  Uri _uri(String path) => Uri.parse('${AppConfig.baseUrl}$path');

  Future<LoginResult> login({
    required String email,
    required String password,
    String deviceName = 'mobile',
  }) async {
    final res = await _send(
      () => http.post(
        _uri('/auth/login'),
        headers: _headers(),
        body: jsonEncode({
          'email': email,
          'password': password,
          'device_name': deviceName,
        }),
      ),
    );

    final body = _decode(res);
    if (res.statusCode == 200 && body['token'] != null && body['user'] != null) {
      return LoginResult(
        token: body['token'].toString(),
        user: AppUser.fromJson(Map<String, dynamic>.from(body['user'] as Map)),
      );
    }
    throw _errorFrom(res.statusCode, body);
  }

  Future<LoginResult> register({
    required String name,
    required String email,
    required String password,
    required String role,
    String deviceName = 'mobile',
  }) async {
    final res = await _send(
      () => http.post(
        _uri('/auth/register'),
        headers: _headers(),
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
          'role': role,
          'device_name': deviceName,
        }),
      ),
    );

    final body = _decode(res);
    if ((res.statusCode == 200 || res.statusCode == 201) &&
        body['token'] != null &&
        body['user'] != null) {
      return LoginResult(
        token: body['token'].toString(),
        user: AppUser.fromJson(Map<String, dynamic>.from(body['user'] as Map)),
      );
    }
    throw _errorFrom(res.statusCode, body);
  }

  Future<AppUser> completeProfile({
    required String token,
    required Map<String, dynamic> data,
  }) async {
    final res = await _send(
      () => http.put(
        _uri('/profile/complete'),
        headers: _headers(token: token),
        body: jsonEncode(data),
      ),
    );

    final body = _decode(res);
    if (res.statusCode == 200 && body['user'] != null) {
      return AppUser.fromJson(Map<String, dynamic>.from(body['user'] as Map));
    }
    throw _errorFrom(res.statusCode, body);
  }

  Future<AppUser> me(String token) async {
    final res = await _send(
      () => http.get(_uri('/me'), headers: _headers(token: token)),
    );

    final body = _decode(res);
    if (res.statusCode == 200 && body['user'] != null) {
      return AppUser.fromJson(Map<String, dynamic>.from(body['user'] as Map));
    }
    throw _errorFrom(res.statusCode, body);
  }

  Future<void> logout(String token) async {
    await _send(
      () => http.post(_uri('/auth/logout'), headers: _headers(token: token)),
    );
  }

  Future<String> forgotPassword(String email) async {
    final res = await _send(
      () => http.post(
        _uri('/auth/forgot-password'),
        headers: _headers(),
        body: jsonEncode({'email': email}),
      ),
    );

    final body = _decode(res);
    if (res.statusCode == 200) {
      return (body['message'] ?? 'Kode verifikasi berhasil dikirim.').toString();
    }
    throw _errorFrom(res.statusCode, body);
  }

  Future<List<LowonganModel>?> tryFetchJobs({
    String? token,
    String query = '',
    String? search,
    String kategori = '',
    String? category,
  }) async {
    final effectiveSearch = (search != null && search.trim().isNotEmpty)
        ? search.trim()
        : query.trim();
    final effectiveCategory = (category != null && category.trim().isNotEmpty)
        ? category.trim()
        : kategori.trim();

    final params = <String, String>{
      if (effectiveSearch.isNotEmpty) 'q': effectiveSearch,
      if (effectiveCategory.isNotEmpty &&
          effectiveCategory.toLowerCase() != 'semua')
        'kategori': effectiveCategory,
    };
    try {
      final uri = _uri('/jobs').replace(
        queryParameters: params.isEmpty ? null : params,
      );

      final res = await _send(
        () => http.get(uri, headers: _headers(token: token)),
      );

      final body = _decode(res);
      if (res.statusCode == 200 && body['data'] is List) {
        return (body['data'] as List)
            .whereType<Map>()
            .map((item) => LowonganModel.fromJson(Map<String, dynamic>.from(item)))
            .toList();
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  Future<List<LowonganModel>> fetchJobs({
    String? token,
    String query = '',
    String? search,
    String kategori = '',
    String? category,
  }) async {
    final res = await tryFetchJobs(
      token: token,
      query: query,
      search: search,
      kategori: kategori,
      category: category,
    );
    return res ?? const <LowonganModel>[];
  }

  Future<List<Map<String, dynamic>>?> fetchNotifications({String? token}) async {
    try {
      final res = await _send(
        () => http.get(_uri('/notifications'), headers: _headers(token: token)),
      );
      final body = _decode(res);
      if (res.statusCode == 200 && body['data'] is List) {
        return (body['data'] as List)
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  Future<void> markNotificationsRead({String? token}) async {
    try {
      await _send(
        () => http.post(
          _uri('/notifications/read'),
          headers: _headers(token: token),
        ),
      );
    } catch (_) {}
  }

  Future<Map<String, dynamic>?> fetchJobDetail(
    int jobId, {
    String? token,
  }) async {
    try {
      final res = await _send(
        () => http.get(_uri('/jobs/$jobId'), headers: _headers(token: token)),
      );
      final body = _decode(res);
      if (res.statusCode == 200 && body['data'] is Map) {
        return Map<String, dynamic>.from(body['data'] as Map);
      }
    } catch (_) {}
    return null;
  }

  Future<List<LowonganModel>?> fetchBookmarks(String token) async {
    try {
      final res = await _send(
        () => http.get(_uri('/bookmarks'), headers: _headers(token: token)),
      );
      final body = _decode(res);
      if (res.statusCode == 200 && body['data'] is List) {
        return (body['data'] as List)
            .whereType<Map>()
            .map((item) => LowonganModel.fromJson(Map<String, dynamic>.from(item)))
            .toList();
      }
    } catch (_) {}
    return null;
  }

  Future<List<Map<String, dynamic>>?> fetchJobHistory(String token) async {
    try {
      final res = await _send(
        () => http.get(_uri('/jobs-history'), headers: _headers(token: token)),
      );
      final body = _decode(res);
      if (res.statusCode == 200 && body['data'] is List) {
        return (body['data'] as List)
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      }
    } catch (_) {}
    return null;
  }

  Future<List<CompanyModel>> fetchCompanies({
    String query = '',
    String industri = '',
  }) async {
    final params = <String, String>{
      if (query.trim().isNotEmpty) 'q': query.trim(),
      if (industri.trim().isNotEmpty && industri.toLowerCase() != 'semua industri')
        'industri': industri.trim(),
    };
    try {
      final uri = _uri('/companies').replace(
        queryParameters: params.isEmpty ? null : params,
      );

      final res = await _send(() => http.get(uri, headers: _headers()));
      final body = _decode(res);
      if (res.statusCode == 200 && body['data'] is List) {
        return (body['data'] as List)
            .whereType<Map>()
            .map((item) => CompanyModel.fromJson(Map<String, dynamic>.from(item)))
            .toList();
      }
    } catch (_) {}
    return const <CompanyModel>[];
  }

  Future<bool> toggleJobBookmark({
    required String token,
    required int jobId,
  }) async {
    try {
      final res = await _send(
        () => http.post(
          _uri('/jobs/$jobId/bookmark'),
          headers: _headers(token: token),
        ),
      );

      final body = _decode(res);
      if (res.statusCode == 200) {
        return body['is_bookmarked'] == true;
      }
    } catch (_) {}
    return false;
  }

  Future<CompanyModel?> fetchCompanyDetail(
    int companyId, {
    String? token,
  }) async {
    try {
      final res = await _send(
        () => http.get(_uri('/companies/$companyId'), headers: _headers(token: token)),
      );
      final body = _decode(res);
      if (res.statusCode == 200 && body['data'] is Map) {
        return CompanyModel.fromJson(Map<String, dynamic>.from(body['data'] as Map));
      }
    } catch (_) {}
    return null;
  }

  Future<int?> fetchTokenBalance(String token) async {
    try {
      final res = await _send(
        () => http.get(_uri('/tokens/balance'), headers: _headers(token: token)),
      );

      final body = _decode(res);
      if (res.statusCode == 200 && body['token_balance'] != null) {
        return (body['token_balance'] as num).toInt();
      }
    } catch (_) {}
    return null;
  }

  Future<List<PsikotesModuleModel>> fetchPsikotes({String? token}) async {
    final body = await _requestJson(
      () => http.get(_uri('/psikotes'), headers: _headers(token: token)),
    );
    final list = body['data'];
    if (list is List) {
      return list
          .whereType<Map>()
          .map((e) => PsikotesModuleModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }
    return const <PsikotesModuleModel>[];
  }

  Future<Map<String, dynamic>> startPsikotes({
    required String token,
    required int testId,
  }) {
    return _requestJson(
      () => http.post(
        _uri('/psikotes/$testId/start'),
        headers: _headers(token: token),
      ),
    );
  }

  Future<Map<String, dynamic>> submitPsikotesAnswer({
    required String token,
    required int attemptId,
    required int questionId,
    required int optionId,
  }) {
    return _requestJson(
      () => http.post(
        _uri('/psikotes/attempts/$attemptId/answer'),
        headers: _headers(token: token),
        body: jsonEncode({
          'question_id': questionId,
          'option_id': optionId,
        }),
      ),
    );
  }

  Future<Map<String, dynamic>> submitPsikotes({
    required String token,
    required int attemptId,
  }) {
    return _requestJson(
      () => http.post(
        _uri('/psikotes/attempts/$attemptId/submit'),
        headers: _headers(token: token),
      ),
    );
  }

  Future<List<Map<String, dynamic>>> fetchPsikotesHistory(String token) async {
    final body = await _requestJson(
      () => http.get(_uri('/psikotes/history'), headers: _headers(token: token)),
    );
    final list = body['data'];
    if (list is List) {
      return list
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
    return const <Map<String, dynamic>>[];
  }

  Future<Map<String, dynamic>> fetchPsikotesAttemptDetail({
    required String token,
    required int attemptId,
  }) {
    return _requestJson(
      () => http.get(
        _uri('/psikotes/attempts/$attemptId'),
        headers: _headers(token: token),
      ),
    );
  }

  Future<List<Map<String, dynamic>>> fetchTokenPackages({String? token}) async {
    final body = await _requestJson(
      () => http.get(_uri('/tokens/packages'), headers: _headers(token: token)),
    );
    final list = body['data'];
    if (list is List) {
      return list
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
    return const <Map<String, dynamic>>[];
  }

  Future<Map<String, dynamic>> purchaseTokenPackage({
    required String token,
    required int packageId,
  }) {
    return _requestJson(
      () => http.post(
        _uri('/tokens/purchase'),
        headers: _headers(token: token),
        body: jsonEncode({'package_id': packageId}),
      ),
    );
  }

  Future<Map<String, dynamic>> confirmSandboxTokenPurchase({
    required String token,
    required String orderId,
    required String paymentType,
  }) {
    return _requestJson(
      () => http.post(
        _uri('/tokens/purchases/$orderId/confirm'),
        headers: _headers(token: token),
        body: jsonEncode({'payment_type': paymentType}),
      ),
    );
  }

  // ---------------------------------------------------------------- helpers

  Future<Map<String, dynamic>> _requestJson(
    Future<http.Response> Function() request,
  ) async {
    final res = await _send(request);
    final body = _decode(res);
    if (res.statusCode >= 200 && res.statusCode < 300) {
      return body;
    }
    throw _errorFrom(res.statusCode, body);
  }

  Future<http.Response> _send(Future<http.Response> Function() request) async {
    try {
      return await request().timeout(AppConfig.timeout);
    } on TimeoutException {
      throw const ApiException('Server tidak merespons. Coba lagi sebentar.');
    } catch (_) {
      throw const ApiException(
        'Tidak bisa terhubung ke server. Periksa koneksi internet kamu.',
      );
    }
  }

  Map<String, dynamic> _decode(http.Response res) {
    try {
      final data = jsonDecode(res.body);
      if (data is Map) return Map<String, dynamic>.from(data);
    } catch (_) {}
    return <String, dynamic>{};
  }

  ApiException _errorFrom(int status, Map<String, dynamic> body) {
    // Validasi Laravel: {"message": "...", "errors": {"email": ["..."]}}
    final errors = body['errors'];
    if (status == 422 && errors is Map && errors.isNotEmpty) {
      final first = errors.values.first;
      if (first is List && first.isNotEmpty) {
        return ApiException(first.first.toString(), status);
      }
    }

    final message = body['message'];
    if (message is String && message.isNotEmpty) {
      return ApiException(message, status);
    }

    if (status == 401) {
      return ApiException('Sesi berakhir. Silakan masuk lagi.', status);
    }
    return ApiException('Terjadi kesalahan di server ($status).', status);
  }
}
