import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../core/api_config.dart';
import '../core/env_config.dart';
import '../models/api_response_model.dart';
import '../models/mobile_auth_models.dart';

class ApiClient {
  static final ApiClient instance = ApiClient._internal();
  http.Client _httpClient = http.Client();

  @visibleForTesting
  void setHttpClient(http.Client client) {
    _httpClient = client;
  }

  @visibleForTesting
  void resetHttpClient() {
    _httpClient = http.Client();
  }

  ApiClient._internal();

  static const String _accessTokenKey = 'auth_access_token';
  static const String _refreshTokenKey = 'auth_refresh_token';

  String? _accessToken;
  String? _refreshToken;

  String? get accessToken => _accessToken;
  String? get refreshToken => _refreshToken;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _accessToken = prefs.getString(_accessTokenKey);
    _refreshToken = prefs.getString(_refreshTokenKey);
  }

  Future<void> saveTokens({required String accessToken, required String refreshToken}) async {
    _accessToken = accessToken;
    _refreshToken = refreshToken;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_accessTokenKey, accessToken);
    await prefs.setString(_refreshTokenKey, refreshToken);
  }

  Future<void> clearTokens() async {
    _accessToken = null;
    _refreshToken = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_accessTokenKey);
    await prefs.remove(_refreshTokenKey);
  }

  Uri _buildUri(String path, [Map<String, dynamic>? queryParameters]) {
    final base = ApiConfig.baseUrl.endsWith('/')
        ? ApiConfig.baseUrl.substring(0, ApiConfig.baseUrl.length - 1)
        : ApiConfig.baseUrl;
    final cleanPath = path.startsWith('/') ? path : '/$path';
    final fullUrl = '$base$cleanPath';
    return Uri.parse(fullUrl).replace(queryParameters: queryParameters);
  }

  Map<String, String> _buildHeaders({bool requiresAuth = false, Map<String, String>? extraHeaders}) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'X-Client-App': 'ATIRATH_MOBILE',
      'X-Client-Key': 'atirath-sec-app-key-2026',
    };
    if (requiresAuth && _accessToken != null && _accessToken!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_accessToken';
    }
    if (extraHeaders != null) {
      headers.addAll(extraHeaders);
    }
    return headers;
  }

  Future<ApiResponse<T>> get<T>(
    String endpoint, {
    Map<String, dynamic>? queryParams,
    bool requiresAuth = false,
    T Function(dynamic)? fromJson,
  }) async {
    try {
      final uri = _buildUri(endpoint, queryParams);
      if (kDebugMode) {
        debugPrint('[API GET] Request -> $uri');
      }

      final response = await _httpClient
          .get(uri, headers: _buildHeaders(requiresAuth: requiresAuth))
          .timeout(EnvConfig.apiTimeout);

      if (kDebugMode) {
        debugPrint('[API GET] Response (${response.statusCode}) -> ${response.body}');
      }

      if (response.statusCode == 401 && requiresAuth && _refreshToken != null) {
        final refreshed = await _attemptTokenRefresh();
        if (refreshed) {
          return await get<T>(
            endpoint,
            queryParams: queryParams,
            requiresAuth: requiresAuth,
            fromJson: fromJson,
          );
        }
      }

      return _processResponse<T>(response, fromJson);
    } on SocketException catch (e) {
      debugPrint('[API GET SocketException] $e');
      return ApiResponse.error(
        'Cannot connect to server at ${ApiConfig.baseUrl}. Please check your connection.',
        statusCode: 0,
      );
    } on TimeoutException {
      return ApiResponse.error(
        'Request timed out. Please try again.',
        statusCode: 408,
      );
    } catch (e) {
      debugPrint('[API GET Error] $e');
      return ApiResponse.error('Network error: $e', statusCode: 500);
    }
  }

  /// Raw GET request for file/CSV downloads without forcing JSON decoding
  Future<http.Response?> getRaw(
    String endpoint, {
    Map<String, dynamic>? queryParams,
    bool requiresAuth = false,
    Map<String, String>? extraHeaders,
  }) async {
    try {
      final uri = _buildUri(endpoint, queryParams);
      if (kDebugMode) {
        debugPrint('[API GET RAW] Request -> $uri');
      }

      final response = await _httpClient
          .get(
            uri,
            headers: _buildHeaders(
              requiresAuth: requiresAuth,
              extraHeaders: extraHeaders,
            ),
          )
          .timeout(EnvConfig.apiTimeout);

      if (response.statusCode == 401 && requiresAuth && _refreshToken != null) {
        final refreshed = await _attemptTokenRefresh();
        if (refreshed) {
          return await getRaw(
            endpoint,
            queryParams: queryParams,
            requiresAuth: requiresAuth,
            extraHeaders: extraHeaders,
          );
        }
      }

      return response;
    } catch (e) {
      debugPrint('[API GET RAW Error] $e');
      return null;
    }
  }

  Future<ApiResponse<T>> post<T>(
    String endpoint, {
    dynamic body,
    bool requiresAuth = false,
    T Function(dynamic)? fromJson,
  }) async {
    try {
      final uri = _buildUri(endpoint);
      final jsonBody = body != null ? jsonEncode(body) : null;

      if (kDebugMode) {
        debugPrint('[API POST] Request -> $uri | Body: $jsonBody');
      }

      final response = await _httpClient
          .post(
            uri,
            headers: _buildHeaders(requiresAuth: requiresAuth),
            body: jsonBody,
          )
          .timeout(EnvConfig.apiTimeout);

      if (kDebugMode) {
        debugPrint('[API POST] Response (${response.statusCode}) -> ${response.body}');
      }

      if (response.statusCode == 401 && requiresAuth && _refreshToken != null) {
        final refreshed = await _attemptTokenRefresh();
        if (refreshed) {
          return await post<T>(
            endpoint,
            body: body,
            requiresAuth: requiresAuth,
            fromJson: fromJson,
          );
        }
      }

      return _processResponse<T>(response, fromJson);
    } on SocketException catch (e) {
      debugPrint('[API POST SocketException] $e');
      return ApiResponse.error(
        'Cannot connect to server at ${ApiConfig.baseUrl}. Please check your connection.',
        statusCode: 0,
      );
    } on TimeoutException {
      return ApiResponse.error(
        'Request timed out. Please try again.',
        statusCode: 408,
      );
    } catch (e) {
      debugPrint('[API POST Error] $e');
      return ApiResponse.error('Network error: $e', statusCode: 500);
    }
  }

  Future<ApiResponse<T>> put<T>(
    String endpoint, {
    dynamic body,
    bool requiresAuth = false,
    T Function(dynamic)? fromJson,
  }) async {
    try {
      final uri = _buildUri(endpoint);
      final jsonBody = body != null ? jsonEncode(body) : null;

      if (kDebugMode) {
        debugPrint('[API PUT] Request -> $uri | Body: $jsonBody');
      }

      final response = await _httpClient
          .put(
            uri,
            headers: _buildHeaders(requiresAuth: requiresAuth),
            body: jsonBody,
          )
          .timeout(EnvConfig.apiTimeout);

      if (kDebugMode) {
        debugPrint('[API PUT] Response (${response.statusCode}) -> ${response.body}');
      }

      if (response.statusCode == 401 && requiresAuth && _refreshToken != null) {
        final refreshed = await _attemptTokenRefresh();
        if (refreshed) {
          return await put<T>(
            endpoint,
            body: body,
            requiresAuth: requiresAuth,
            fromJson: fromJson,
          );
        }
      }

      return _processResponse<T>(response, fromJson);
    } on SocketException catch (e) {
      debugPrint('[API PUT SocketException] $e');
      return ApiResponse.error(
        'Cannot connect to server at ${ApiConfig.baseUrl}. Please check your connection.',
        statusCode: 0,
      );
    } on TimeoutException {
      return ApiResponse.error(
        'Request timed out. Please try again.',
        statusCode: 408,
      );
    } catch (e) {
      debugPrint('[API PUT Error] $e');
      return ApiResponse.error('Network error: $e', statusCode: 500);
    }
  }

  Future<ApiResponse<T>> delete<T>(
    String endpoint, {
    dynamic body,
    bool requiresAuth = false,
    T Function(dynamic)? fromJson,
  }) async {
    try {
      final uri = _buildUri(endpoint);
      final jsonBody = body != null ? jsonEncode(body) : null;

      if (kDebugMode) {
        debugPrint('[API DELETE] Request -> $uri | Body: $jsonBody');
      }

      final response = await _httpClient
          .delete(
            uri,
            headers: _buildHeaders(requiresAuth: requiresAuth),
            body: jsonBody,
          )
          .timeout(EnvConfig.apiTimeout);

      if (kDebugMode) {
        debugPrint('[API DELETE] Response (${response.statusCode}) -> ${response.body}');
      }

      if (response.statusCode == 401 && requiresAuth && _refreshToken != null) {
        final refreshed = await _attemptTokenRefresh();
        if (refreshed) {
          return await delete<T>(
            endpoint,
            body: body,
            requiresAuth: requiresAuth,
            fromJson: fromJson,
          );
        }
      }

      return _processResponse<T>(response, fromJson);
    } on SocketException catch (e) {
      debugPrint('[API DELETE SocketException] $e');
      return ApiResponse.error(
        'Cannot connect to server at ${ApiConfig.baseUrl}. Please check your connection.',
        statusCode: 0,
      );
    } on TimeoutException {
      return ApiResponse.error(
        'Request timed out. Please try again.',
        statusCode: 408,
      );
    } catch (e) {
      debugPrint('[API DELETE Error] $e');
      return ApiResponse.error('Network error: $e', statusCode: 500);
    }
  }

  ApiResponse<T> _processResponse<T>(http.Response response, T Function(dynamic)? fromJson) {
    try {
      if (response.body.isEmpty) {
        if (response.statusCode >= 200 && response.statusCode < 300) {
          return ApiResponse<T>(
            success: true,
            statusCode: response.statusCode,
          );
        } else {
          return ApiResponse.error(
            'Server returned status ${response.statusCode}',
            statusCode: response.statusCode,
          );
        }
      }

      final dynamic decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        return ApiResponse<T>.fromJson(decoded, fromJson, statusCode: response.statusCode);
      } else if (decoded is List) {
        final data = fromJson != null ? fromJson(decoded) : (decoded as T?);
        return ApiResponse<T>(
          success: response.statusCode >= 200 && response.statusCode < 300,
          data: data,
          statusCode: response.statusCode,
        );
      } else {
        if (response.statusCode >= 200 && response.statusCode < 300) {
          return ApiResponse<T>(
            success: true,
            message: decoded.toString(),
            statusCode: response.statusCode,
          );
        }
        return ApiResponse.error(
          decoded.toString(),
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      debugPrint('[API Decode Error] $e | Raw: ${response.body}');
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return ApiResponse<T>(
          success: true,
          message: response.body.isNotEmpty ? response.body : 'Operation successful',
          statusCode: response.statusCode,
        );
      }
      return ApiResponse.error(
        'Server returned error (${response.statusCode}): ${response.body}',
        statusCode: response.statusCode,
      );
    }
  }

  Future<bool> _attemptTokenRefresh() async {
    if (_refreshToken == null || _refreshToken!.isEmpty) return false;
    try {
      final uri = _buildUri(ApiConfig.refreshToken);
      final response = await _httpClient.post(
        uri,
        headers: _buildHeaders(requiresAuth: false),
        body: jsonEncode(RefreshTokenRequest(refreshToken: _refreshToken!).toJson()),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonMap = jsonDecode(response.body);
        final apiResp = ApiResponse<MobileAuthResponse>.fromJson(
          jsonMap,
          (d) => MobileAuthResponse.fromJson(d as Map<String, dynamic>),
        );

        if (apiResp.success && apiResp.data != null) {
          await saveTokens(
            accessToken: apiResp.data!.accessToken,
            refreshToken: apiResp.data!.refreshToken,
          );
          return true;
        }
      }
    } catch (e) {
      debugPrint('[API Refresh Token Error] $e');
    }

    // Refresh failed -> clear stale tokens
    await clearTokens();
    return false;
  }
}
