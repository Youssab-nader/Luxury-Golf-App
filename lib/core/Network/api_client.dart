import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:luxury_golf_app/core/Config/api_config.dart';
import 'package:luxury_golf_app/core/Config/app_keys_config.dart';
import 'package:luxury_golf_app/core/Data/Local_data/local_storage_service.dart';

class ApiException implements Exception {
  final int statusCode;
  final String name;
  final String message;
  final String? wayToSolve;

  const ApiException({
    required this.statusCode,
    required this.message,
    this.name = 'ApiException',
    this.wayToSolve,
  });

  @override
  String toString() {
    final hint =
        (wayToSolve != null && wayToSolve!.trim().isNotEmpty)
            ? ' ($wayToSolve)'
            : '';
    return '[$statusCode] $message$hint';
  }
}

/// Lightweight HTTP client with automatic JWT Bearer token attachment,
/// `Set-Cookie: token=...` capture, and backend error-format parsing.
class ApiClient {
  ApiClient({
    http.Client? client,
    String? baseUrl,
    String? Function()? tokenProvider,
    Future<void> Function(String token)? onTokenReceived,
  }) : _client = client ?? http.Client(),
       _baseUrl = (baseUrl ?? ApiConfig.baseUrl).replaceAll(RegExp(r'/+$'), ''),
       _tokenProvider = tokenProvider ?? _defaultReadToken,
       _onTokenReceived = onTokenReceived ?? _defaultSaveToken;

  final http.Client _client;
  final String _baseUrl;
  final String? Function() _tokenProvider;
  final Future<void> Function(String token) _onTokenReceived;

  static String? _defaultReadToken() {
    try {
      return PreferencesManager().getString(key: AppKeysConfig.authTokenKey);
    } catch (_) {
      return null;
    }
  }

  static Future<void> _defaultSaveToken(String token) async {
    try {
      await PreferencesManager().setString(
        key: AppKeysConfig.authTokenKey,
        value: token,
      );
    } catch (_) {}
  }

  Uri _buildUri(String path, [Map<String, dynamic>? queryParameters]) {
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse('$_baseUrl$normalizedPath');
    if (queryParameters == null || queryParameters.isEmpty) return uri;

    final filtered = <String, dynamic>{};
    for (final entry in queryParameters.entries) {
      final val = entry.value;
      if (val == null) continue;
      if (val is String && val.trim().isEmpty) continue;
      if (val is List) {
        if (val.isNotEmpty) {
          filtered[entry.key] = val.map((e) => e.toString()).toList();
        }
      } else {
        filtered[entry.key] = val.toString();
      }
    }
    return filtered.isEmpty ? uri : uri.replace(queryParameters: filtered);
  }

  Map<String, String> _headers({Map<String, String>? extra}) {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
    final token = _tokenProvider();
    if (token != null && token.trim().isNotEmpty) {
      headers['Authorization'] = 'Bearer ${token.trim()}';
    }
    if (extra != null) headers.addAll(extra);
    return headers;
  }

  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    final response = await _client
        .get(_buildUri(path, queryParameters), headers: _headers())
        .timeout(ApiConfig.timeout);
    return _handleResponse(response);
  }

  Future<dynamic> post(
    String path, {
    Object? body,
    Map<String, dynamic>? queryParameters,
  }) async {
    final response = await _client
        .post(
          _buildUri(path, queryParameters),
          headers: _headers(),
          body: body == null ? null : jsonEncode(body),
        )
        .timeout(ApiConfig.timeout);
    return _handleResponse(response);
  }

  Future<dynamic> put(
    String path, {
    Object? body,
    Map<String, dynamic>? queryParameters,
  }) async {
    final response = await _client
        .put(
          _buildUri(path, queryParameters),
          headers: _headers(),
          body: body == null ? null : jsonEncode(body),
        )
        .timeout(ApiConfig.timeout);
    return _handleResponse(response);
  }

  Future<dynamic> delete(
    String path, {
    Object? body,
    Map<String, dynamic>? queryParameters,
  }) async {
    final request = http.Request('DELETE', _buildUri(path, queryParameters));
    request.headers.addAll(_headers());
    if (body != null) {
      request.body = jsonEncode(body);
    }
    final streamed = await _client.send(request).timeout(ApiConfig.timeout);
    final response = await http.Response.fromStream(streamed);
    return _handleResponse(response);
  }

  Future<dynamic> _handleResponse(http.Response response) async {
    // Capture JWT if backend sends it inside Set-Cookie: token=<jwt>
    final setCookie = response.headers['set-cookie'];
    if (setCookie != null) {
      final match = RegExp(r'token=([^;\s]+)').firstMatch(setCookie);
      if (match != null && match.group(1) != null) {
        await _onTokenReceived(match.group(1)!);
      }
    }

    final raw = response.body.trim();
    dynamic decoded;
    if (raw.isNotEmpty) {
      try {
        decoded = jsonDecode(raw);
      } catch (_) {
        decoded = raw;
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    if (decoded is Map<String, dynamic>) {
      throw ApiException(
        statusCode: response.statusCode,
        name: decoded['name']?.toString() ?? 'ApiError',
        message: decoded['message']?.toString() ?? 'Request failed',
        wayToSolve:
            (decoded['wayToSolve'] ?? decoded['way to solve'] ?? decoded['hint'])
                ?.toString(),
      );
    }

    if (decoded is List && decoded.isNotEmpty && decoded.first is Map) {
      final first = decoded.first as Map;
      throw ApiException(
        statusCode: response.statusCode,
        name: first['name']?.toString() ?? 'ValidationError',
        message: first['message']?.toString() ?? 'Validation failed',
        wayToSolve:
            (first['wayToSolve'] ?? first['way to solve'])?.toString(),
      );
    }

    throw ApiException(
      statusCode: response.statusCode,
      message: raw.isNotEmpty ? raw : 'HTTP ${response.statusCode}',
    );
  }

  void close() => _client.close();
}
