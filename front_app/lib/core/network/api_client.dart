import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_config.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient({
    http.Client? httpClient,
    String? baseUrl,
    Duration timeout = ApiConfig.timeout,
  }) : _http = httpClient ?? http.Client(),
       _baseUrl = baseUrl ?? ApiConfig.baseUrl,
       _timeout = timeout;

  final http.Client _http;
  final String _baseUrl;
  final Duration _timeout;
  String? _token;
  FutureOr<void> Function()? _onUnauthorized;

  void setToken(String token) => _token = token;
  void clearToken() => _token = null;
  void setUnauthorizedHandler(FutureOr<void> Function()? handler) {
    _onUnauthorized = handler;
  }

  Future<Map<String, dynamic>> get(String path, {bool authenticated = true}) {
    return _send(method: 'GET', path: path, authenticated: authenticated);
  }

  Future<Map<String, dynamic>> post(
    String path, {
    Object? body,
    bool authenticated = true,
  }) {
    return _send(
      method: 'POST',
      path: path,
      body: body,
      authenticated: authenticated,
    );
  }

  Future<Map<String, dynamic>> _send({
    required String method,
    required String path,
    Object? body,
    required bool authenticated,
  }) async {
    try {
      final request = http.Request(method, _uri(path))
        ..headers.addAll(_headers(authenticated));

      if (body != null) {
        request.body = jsonEncode(body);
      }

      final streamed = await _http.send(request).timeout(_timeout);
      final response = await http.Response.fromStream(streamed);
      final decoded = _decodeBody(response);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return decoded;
      }

      if (authenticated && response.statusCode == 401) {
        await _onUnauthorized?.call();
      }

      throw ApiException(
        _errorMessage(decoded, response.statusCode),
        statusCode: response.statusCode,
        type: _exceptionType(response.statusCode),
      );
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException(
        'Request timed out',
        type: ApiExceptionType.network,
      );
    } on http.ClientException catch (e) {
      throw ApiException(e.message, type: ApiExceptionType.network);
    } on FormatException catch (e) {
      throw ApiException(e.message, type: ApiExceptionType.unknown);
    } on Exception catch (e) {
      throw ApiException(e.toString(), type: ApiExceptionType.network);
    }
  }

  Uri _uri(String path) {
    final base = _baseUrl.endsWith('/') ? _baseUrl : '$_baseUrl/';
    final normalizedPath = path.startsWith('/') ? path.substring(1) : path;
    return Uri.parse(base).resolve(normalizedPath);
  }

  Map<String, String> _headers(bool authenticated) {
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (authenticated && _token != null) 'Authorization': 'Bearer $_token',
    };
  }

  Map<String, dynamic> _decodeBody(http.Response response) {
    if (response.body.isEmpty) return <String, dynamic>{};
    final decoded = jsonDecode(response.body);
    if (decoded is Map<String, dynamic>) return decoded;
    throw const FormatException('Expected a JSON object response');
  }

  String _errorMessage(Map<String, dynamic> body, int statusCode) {
    final error = body['error'];
    if (error is String && error.isNotEmpty) return error;
    return 'Request failed with status $statusCode';
  }

  ApiExceptionType _exceptionType(int statusCode) {
    return switch (statusCode) {
      401 => ApiExceptionType.unauthorized,
      422 => ApiExceptionType.validation,
      429 => ApiExceptionType.rateLimited,
      >= 500 => ApiExceptionType.server,
      _ => ApiExceptionType.unknown,
    };
  }
}
