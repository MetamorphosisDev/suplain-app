import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';

import '../../../core/utils/token_storage.dart';
import '../../../core/utils/connection_handler.dart';
import 'api_cache.dart';

class APIClient {
  static const String _baseUrl = 'https://suplain-api-two.vercel.app/api';

  static final Dio _dio = Dio(
    BaseOptions(
      baseUrl: _baseUrl,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      validateStatus: (status) => true,
    ),
  )..interceptors.add(DioCacheInterceptor(options: APICache.options));

  // JSON headers.
  static Future<Map<String, String>> _headers() async {
    final token = await TokenStorage.getToken();

    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  // Multipart headers.
  static Future<Map<String, String>> _multipartHeaders() async {
    final token = await TokenStorage.getToken();

    return {
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  // Handle API response.
  static dynamic _handleResponse(Response response) {
    final body = response.data;
    final statusCode = response.statusCode ?? 0;

    if (statusCode >= 200 && statusCode < 300) {
      return body;
    }

    final message = body is Map ? body['message'] : null;
    final errors = body is Map ? body['error'] : null;

    if (errors is Map) {
      final messages = errors.values
          .whereType<List>()
          .expand((value) => value)
          .whereType<String>()
          .toList();

      if (messages.isNotEmpty) {
        throw Exception(messages.join('\n'));
      }
    }

    throw Exception(message ?? 'Request gagal');
  }

  // Global request and connection handling.
  static Future<dynamic> _request(
    Future<Response<dynamic>> Function() request,
  ) async {
    try {
      // DEBUG: We can't easily log the URL here without executing the request
      // The URL will be logged by Dio's interceptor if we add one
      final response = await request();

      return _handleResponse(response);
    } on DioException catch (error) {
      final isConnectionError =
          error.type == DioExceptionType.connectionError ||
          error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.sendTimeout ||
          error.type == DioExceptionType.receiveTimeout;

      if (isConnectionError) {
        ConnectionHandler.show();
      }

      rethrow;
    }
  }

  // GET.
  static Future<dynamic> get(String endpoint) {
    return _request(
      () async =>
          _dio.get(endpoint, options: Options(headers: await _headers())),
    );
  }

  // POST JSON.
  static Future<dynamic> post(String endpoint, Map<String, dynamic> data) {
    return _request(
      () async => _dio.post(
        endpoint,
        data: data,
        options: Options(headers: await _headers()),
      ),
    );
  }

  // POST MULTIPART.
  static Future<dynamic> postMultipart(
    String endpoint,
    Map<String, dynamic> data,
  ) {
    return _request(
      () async => _dio.post(
        endpoint,
        data: FormData.fromMap(data),
        options: Options(
          headers: await _multipartHeaders(),
          contentType: Headers.multipartFormDataContentType,
        ),
      ),
    );
  }

  // PUT JSON.
  static Future<dynamic> put(String endpoint, Map<String, dynamic> data) {
    return _request(
      () async => _dio.put(
        endpoint,
        data: data,
        options: Options(headers: await _headers()),
      ),
    );
  }

  // PUT MULTIPART.
  static Future<dynamic> putMultipart(
    String endpoint,
    Map<String, dynamic> data,
  ) {
    return _request(
      () async => _dio.put(
        endpoint,
        data: FormData.fromMap(data),
        options: Options(
          headers: await _multipartHeaders(),
          contentType: Headers.multipartFormDataContentType,
        ),
      ),
    );
  }

  // PATCH JSON.
  static Future<dynamic> patch(String endpoint, Map<String, dynamic> data) {
    return _request(
      () async => _dio.patch(
        endpoint,
        data: data,
        options: Options(headers: await _headers()),
      ),
    );
  }

  // DELETE.
  static Future<dynamic> delete(String endpoint) {
    return _request(
      () async =>
          _dio.delete(endpoint, options: Options(headers: await _headers())),
    );
  }

  // Check API connection.
  static Future<bool> checkConnection() async {
    try {
      final response = await _dio.get(
        '/categories',
        options: Options(headers: await _headers()),
      );

      final statusCode = response.statusCode ?? 0;

      return statusCode >= 200 && statusCode < 500;
    } on DioException {
      return false;
    }
  }

  // Clear API cache.
  static Future<void> clearCache() async {
    await APICache.clear();
  }

  // Get authentication token.
  static Future<String?> getToken() async {
    return TokenStorage.getToken();
  }
}
