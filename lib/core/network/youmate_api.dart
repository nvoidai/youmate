import 'dart:math';

import 'package:dio/dio.dart';
import '../config/app_config.dart';

class ApiSession {
  ApiSession._();

  static String? _accessToken;

  static String? get accessToken => _accessToken;

  static void setAccessToken(String? value) {
    final token = value?.trim();
    _accessToken = token == null || token.isEmpty ? null : token;
  }

  static void clear() => _accessToken = null;

  static bool get isAuthenticated => _accessToken != null;
}

class YouMateApi {
  YouMateApi({Dio? dio}) : dio = dio ?? _createDio();

  final Dio dio;

  static Dio _createDio() {
    final client = Dio(BaseOptions(
      baseUrl: AppConfig.apiBaseUrl,
      connectTimeout: const Duration(seconds: 12),
      receiveTimeout: const Duration(seconds: 20),
      sendTimeout: const Duration(seconds: 20),
      contentType: Headers.jsonContentType,
      responseType: ResponseType.json,
      headers: const {'Accept': 'application/json'},
    ));

    client.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        final token = ApiSession.accessToken;
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
    ));

    return client;
  }

  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    final response = await dio.get<dynamic>(
      path,
      queryParameters: queryParameters,
    );
    return unwrap(response.data);
  }

  Future<dynamic> post(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
  }) async {
    final response = await dio.post<dynamic>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: Options(headers: headers),
    );
    return unwrap(response.data);
  }

  Future<dynamic> put(String path, {Object? data}) async {
    final response = await dio.put<dynamic>(path, data: data);
    return unwrap(response.data);
  }

  Future<dynamic> patch(String path, {Object? data}) async {
    final response = await dio.patch<dynamic>(path, data: data);
    return unwrap(response.data);
  }

  Future<dynamic> delete(String path, {Object? data}) async {
    final response = await dio.delete<dynamic>(path, data: data);
    return unwrap(response.data);
  }

  static dynamic unwrap(dynamic body) {
    if (body is Map && body.containsKey('data')) return body['data'];
    return body;
  }

  static String errorMessage(Object error) {
    if (error is DioException) {
      final status = error.response?.statusCode;
      final body = error.response?.data;
      if (body is Map && body['error'] is Map) {
        final detail = body['error'] as Map;
        final message = detail['message']?.toString();
        if (message != null && message.isNotEmpty) {
          return status == null ? message : '$status - $message';
        }
      }
      final message = error.message ?? 'Network request failed';
      return status == null ? message : '$status - $message';
    }
    return error.toString().replaceFirst('Exception: ', '');
  }
}

String newClientUuid() {
  final random = Random.secure();
  final bytes = List<int>.generate(16, (_) => random.nextInt(256));
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;
  final hex = bytes.map((value) => value.toRadixString(16).padLeft(2, '0')).join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
      '${hex.substring(12, 16)}-${hex.substring(16, 20)}-'
      '${hex.substring(20, 32)}';
}
