import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';

import 'package:suplain_application/core/utils/token_storage.dart';
import 'package:suplain_application/core/utils/connection_handler.dart';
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

  static Future<Map<String, String>> _headers() async {
    final token = await TokenStorage.getToken();

    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  static Future<Map<String, String>> _multipartHeaders() async {
    final token = await TokenStorage.getToken();

    return {
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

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

  static bool _isCacheableGet(String endpoint) {
    final path = endpoint.split('?').first;
    final normalized = path.startsWith('/') ? path : '/$path';

    return normalized == '/categories' ||
        RegExp(r'^/categories/[^/]+$').hasMatch(normalized) ||
        normalized == '/product-units' ||
        RegExp(r'^/product-units/[^/]+$').hasMatch(normalized) ||
        normalized == '/products' ||
        RegExp(r'^/products/category/[^/]+$').hasMatch(normalized) ||
        (RegExp(r'^/products/[^/]+$').hasMatch(normalized) &&
            normalized != '/products/my') ||
        normalized == '/business-profile';
  }

  static Future<Options> _getOptions(String endpoint) async {
    final cacheOptions = APICache.options.copyWith(
      policy: _isCacheableGet(endpoint)
          ? CachePolicy.request
          : CachePolicy.noCache,
      hitCacheOnNetworkFailure: _isCacheableGet(endpoint),
    );

    return cacheOptions.toOptions().copyWith(headers: await _headers());
  }

  static Future<dynamic> _mutate(Future<dynamic> Function() action) async {
    final result = await action();

    // Clear cache after successful mutation.
    await clearCache();

    return result;
  }

  static Future<dynamic> get(String endpoint) {
    return _request(
      () async => _dio.get(endpoint, options: await _getOptions(endpoint)),
    );
  }

  static Future<dynamic> post(
    String endpoint,
    Map<String, dynamic> data, {
    bool invalidateCache = true,
  }) {
    final request = () => _request(
      () async => _dio.post(
        endpoint,
        data: data,
        options: Options(headers: await _headers()),
      ),
    );

    return invalidateCache ? _mutate(request) : request();
  }

  static Future<dynamic> postMultipart(
    String endpoint,
    Map<String, dynamic> data,
  ) {
    return _mutate(
      () => _request(
        () async => _dio.post(
          endpoint,
          data: FormData.fromMap(data),
          options: Options(
            headers: await _multipartHeaders(),
            contentType: Headers.multipartFormDataContentType,
          ),
        ),
      ),
    );
  }

  static Future<dynamic> put(String endpoint, Map<String, dynamic> data) {
    return _mutate(
      () => _request(
        () async => _dio.put(
          endpoint,
          data: data,
          options: Options(headers: await _headers()),
        ),
      ),
    );
  }

  static Future<dynamic> putMultipart(
    String endpoint,
    Map<String, dynamic> data,
  ) {
    return _mutate(
      () => _request(
        () async => _dio.put(
          endpoint,
          data: FormData.fromMap(data),
          options: Options(
            headers: await _multipartHeaders(),
            contentType: Headers.multipartFormDataContentType,
          ),
        ),
      ),
    );
  }

  static Future<dynamic> patch(String endpoint, Map<String, dynamic> data) {
    return _mutate(
      () => _request(
        () async => _dio.patch(
          endpoint,
          data: data,
          options: Options(headers: await _headers()),
        ),
      ),
    );
  }

  static Future<dynamic> delete(String endpoint) {
    return _mutate(
      () => _request(
        () async =>
            _dio.delete(endpoint, options: Options(headers: await _headers())),
      ),
    );
  }

  static Future<bool> checkConnection() async {
    try {
      final response = await _dio.get(
        '/categories',
        options: APICache.options
            .copyWith(
              policy: CachePolicy.noCache,
              hitCacheOnNetworkFailure: false,
            )
            .toOptions()
            .copyWith(headers: await _headers()),
      );

      final statusCode = response.statusCode ?? 0;

      return statusCode >= 200 && statusCode < 500;
    } on DioException {
      return false;
    }
  }

  static Future<void> clearCache() async {
    await APICache.clear();
  }

  static Future<String?> getToken() async {
    return TokenStorage.getToken();
  }
}
