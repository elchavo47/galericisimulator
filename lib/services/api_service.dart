import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../utils/constants.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class ApiService {
  static const Duration _timeout = Duration(seconds: 15);

  String? _token;

  void setToken(String? token) {
    _token = token;
  }

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  Uri _u(String path) => Uri.parse('${AppConstants.baseUrl}$path');

  Future<dynamic> _handle(Future<http.Response> Function() request) async {
    try {
      final res = await request().timeout(_timeout);
      final body = res.body.isNotEmpty ? jsonDecode(res.body) : {};

      if (res.statusCode >= 200 && res.statusCode < 300) {
        return body;
      } else {
        final msg = (body is Map && body['error'] != null)
            ? body['error'].toString()
            : 'Sunucu hatası (${res.statusCode})';
        throw ApiException(msg, statusCode: res.statusCode);
      }
    } on SocketException {
      throw ApiException('Sunucuya bağlanılamadı. İnternetini kontrol et.');
    } on HttpException {
      throw ApiException('Sunucu isteği başarısız oldu.');
    } on FormatException {
      throw ApiException('Sunucudan geçersiz cevap alındı.');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Beklenmeyen bir hata oluştu: $e');
    }
  }

  // ============ AUTH ============
  Future<dynamic> register(String username, String email, String password) {
    return _handle(() => http.post(
          _u('/auth/register'),
          headers: _headers,
          body: jsonEncode({
            'username': username,
            'email': email,
            'password': password,
          }),
        ));
  }

  Future<dynamic> login(String email, String password) {
    return _handle(() => http.post(
          _u('/auth/login'),
          headers: _headers,
          body: jsonEncode({'email': email, 'password': password}),
        ));
  }


  // ============ PROFILE ============
  Future<dynamic> getCurrentUser() async {
    ApiException? lastError;
    for (final path in const ['/auth/me', '/user/profile', '/users/me']) {
      try {
        return await _handle(() => http.get(_u(path), headers: _headers));
      } on ApiException catch (e) {
        lastError = e;
        if (e.statusCode != 404) rethrow;
      }
    }
    throw lastError ?? ApiException('Profil servisi bulunamadı.');
  }

  Future<dynamic> updateAvatar(String avatarId) {
    return _handle(() => http.patch(
          _u('/user/profile'),
          headers: _headers,
          body: jsonEncode({'avatar_id': avatarId}),
        ));
  }

  // ============ VEHICLES ============
  Future<dynamic> getMyVehicles() {
    return _handle(() => http.get(_u('/vehicles/my-vehicles'), headers: _headers));
  }

  Future<dynamic> buyVehicle(Map<String, dynamic> payload) {
    return _handle(() => http.post(
          _u('/vehicles/buy'),
          headers: _headers,
          body: jsonEncode(payload),
        ));
  }

  Future<dynamic> sellVehicle(int vehicleId, double price) {
    return _handle(() => http.post(
          _u('/vehicles/$vehicleId/sell'),
          headers: _headers,
          body: jsonEncode({'sellingPrice': price}),
        ));
  }

  Future<dynamic> getMarketListings() {
    return _handle(() => http.get(_u('/vehicles/market'), headers: _headers));
  }

  // ============ INSPECTION ============
  Future<dynamic> inspectVehicle(int vehicleId, String type) {
    return _handle(() => http.post(
          _u('/inspection/inspect'),
          headers: _headers,
          body: jsonEncode({'vehicleId': vehicleId, 'inspectionType': type}),
        ));
  }

  // ============ GARAGE ============
  Future<dynamic> upgradeGarage(int targetLevel) {
    return _handle(() => http.post(
          _u('/garage/upgrade'),
          headers: _headers,
          body: jsonEncode({'targetLevel': targetLevel}),
        ));
  }

  // ============ TRANSACTIONS ============
  Future<dynamic> makeOffer(int vehicleId, double offeredPrice) {
    return _handle(() => http.post(
          _u('/transaction/offer'),
          headers: _headers,
          body: jsonEncode({'vehicleId': vehicleId, 'offeredPrice': offeredPrice}),
        ));
  }

  Future<dynamic> negotiate(int transactionId, double counterOffer, String reason) {
    return _handle(() => http.post(
          _u('/transaction/$transactionId/negotiate'),
          headers: _headers,
          body: jsonEncode({'counterOffer': counterOffer, 'reason': reason}),
        ));
  }

  Future<dynamic> completeTransaction(int transactionId, double finalPrice) {
    return _handle(() => http.post(
          _u('/transaction/$transactionId/complete'),
          headers: _headers,
          body: jsonEncode({'finalPrice': finalPrice}),
        ));
  }

  // ============ STATS ============
  Future<dynamic> getUserStats() {
    return _handle(() => http.get(_u('/user/stats'), headers: _headers));
  }

  // ============ HEALTH CHECK (splash ekranı için) ============
  Future<bool> pingServer() async {
    try {
      final res = await http
          .get(_u('/health'), headers: _headers)
          .timeout(const Duration(seconds: 6));
      return res.statusCode >= 200 && res.statusCode < 400;
    } catch (_) {
      return false;
    }
  }
}
