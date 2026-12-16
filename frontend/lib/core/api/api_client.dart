import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'api_config.dart';
import 'api_exception.dart';

/// Klien HTTP tunggal untuk semua panggilan ke Laravel.
/// Menyimpan token Sanctum (tetap ada setelah aplikasi ditutup) dan
/// mengubah semua kegagalan menjadi [ApiException].
class ApiClient {
  ApiClient._();
  static final ApiClient instance = ApiClient._();

  static const _tokenKey = 'pawmily_token';
  static const _timeout = Duration(seconds: 20);

  String? _token;
  String? get token => _token;
  bool get hasToken => _token != null && _token!.isNotEmpty;

  /// Dipanggil saat server menjawab 401 (token kedaluwarsa/dicabut).
  final ValueNotifier<int> sessionExpired = ValueNotifier(0);

  Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _token = prefs.getString(_tokenKey);
    } catch (_) {
      _token = null;
    }
  }

  Future<void> saveToken(String token) async {
    _token = token;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, token);
    } catch (_) {}
  }

  Future<void> clearToken() async {
    _token = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_tokenKey);
    } catch (_) {}
  }

  Map<String, String> get _headers => {
        'Accept': 'application/json',
        if (hasToken) 'Authorization': 'Bearer $_token',
      };

  Uri _uri(String path, [Map<String, dynamic>? query]) {
    final q = <String, String>{
      for (final e in (query ?? {}).entries)
        if (e.value != null) e.key: e.value.toString(),
    };
    return Uri.parse('${ApiConfig.baseUrl}$path').replace(queryParameters: q.isEmpty ? null : q);
  }

  Future<Map<String, dynamic>> get(String path, {Map<String, dynamic>? query}) =>
      _send(() => http.get(_uri(path, query), headers: _headers));

  Future<Map<String, dynamic>> post(String path, {Map<String, dynamic>? body}) => _send(
        () => http.post(
          _uri(path),
          headers: {..._headers, 'Content-Type': 'application/json'},
          body: jsonEncode(body ?? {}),
        ),
      );

  Future<Map<String, dynamic>> delete(String path) =>
      _send(() => http.delete(_uri(path), headers: _headers));

  /// Unggah berkas (bukti transfer, foto follow-up, foto profil).
  Future<Map<String, dynamic>> postMultipart(
    String path, {
    Map<String, String> fields = const {},
    String? fileField,
    Uint8List? fileBytes,
    String fileName = 'upload.jpg',
  }) =>
      _send(() async {
        final req = http.MultipartRequest('POST', _uri(path))
          ..headers.addAll(_headers)
          ..fields.addAll(fields);
        if (fileField != null && fileBytes != null) {
          req.files.add(http.MultipartFile.fromBytes(fileField, fileBytes, filename: fileName));
        }
        return http.Response.fromStream(await req.send());
      });

  Future<Map<String, dynamic>> _send(Future<http.Response> Function() call) async {
    final http.Response res;
    try {
      res = await call().timeout(_timeout);
    } on TimeoutException {
      throw ApiException('The server took too long to respond. Please try again.');
    } catch (_) {
      throw ApiException("Can't reach the server. Make sure the backend is running and you're online.");
    }

    Map<String, dynamic> json = const {};
    if (res.body.isNotEmpty) {
      try {
        final decoded = jsonDecode(res.body);
        if (decoded is Map<String, dynamic>) json = decoded;
      } catch (_) {}
    }

    if (res.statusCode >= 200 && res.statusCode < 300) return json;

    final errors = <String, List<String>>{};
    final raw = json['errors'];
    if (raw is Map) {
      raw.forEach((k, v) {
        errors['$k'] = v is List ? v.map((e) => '$e').toList() : ['$v'];
      });
    }
    var message = (json['message'] as String?) ?? 'Something went wrong (${res.statusCode}).';
    if (errors.isNotEmpty) message = errors.values.first.first;
    if (res.statusCode >= 500) message = 'The server had a problem. Please try again.';

    if (res.statusCode == 401 && hasToken) {
      await clearToken();
      sessionExpired.value++;
    }
    throw ApiException(message, status: res.statusCode, errors: errors);
  }
}
