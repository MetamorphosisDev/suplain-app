import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';

import '../../utils/token_storage.dart';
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

  // Headers
  static Future<Map<String, String>> _headers() async {
    final token = await TokenStorage.getToken();

    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  // Handler
  static dynamic _handleResponse(Response response) {
    final body = response.data;

    if (response.statusCode! >= 200 && response.statusCode! < 300) {
      return body;
    }

    final message = body is Map ? body['message'] : null;

    throw Exception(message ?? 'Request gagal');
  }

  // GET
  static Future<dynamic> get(String endpoint) async {
    final response = await _dio.get(
      endpoint,
      options: Options(headers: await _headers()),
    );

    return _handleResponse(response);
  }

  // POST
  static Future<dynamic> post(
    String endpoint,
    Map<String, dynamic> data,
  ) async {
    final response = await _dio.post(
      endpoint,
      data: data,
      options: Options(headers: await _headers()),
    );

    return _handleResponse(response);
  }

  // PUT
  static Future<dynamic> put(String endpoint, Map<String, dynamic> data) async {
    final response = await _dio.put(
      endpoint,
      data: data,
      options: Options(headers: await _headers()),
    );

    return _handleResponse(response);
  }

  // PATCH
  static Future<dynamic> patch(
    String endpoint,
    Map<String, dynamic> data,
  ) async {
    final response = await _dio.patch(
      endpoint,
      data: data,
      options: Options(headers: await _headers()),
    );

    return _handleResponse(response);
  }

  // DELETE
  static Future<dynamic> delete(String endpoint) async {
    final response = await _dio.delete(
      endpoint,
      options: Options(headers: await _headers()),
    );

    return _handleResponse(response);
  }

  // Clear cache
  static Future<void> clearCache() async {
    await APICache.clear();
  }

  // Token
  static Future<String?> getToken() async {
    return TokenStorage.getToken();
  }
}
