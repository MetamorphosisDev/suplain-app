import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../utils/token_storage.dart';

class APIClient {
  static const String _baseUrl = 'https://suplain-api-two.vercel.app/api';

  // Handle response
  static dynamic _handleResponse(http.Response response) {
    final body = response.body.isNotEmpty ? jsonDecode(response.body) : null;

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body;
    }

    final message = body is Map<String, dynamic>
        ? body['message'] ?? 'Request gagal'
        : 'Request gagal (${response.statusCode})';

    throw Exception(message);
  }

  // Handle connection error
  static Exception _connectionError(dynamic error) {
    if (error is SocketException || error is http.ClientException) {
      return Exception(
        'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.',
      );
    }

    return Exception(error);
  }

  // Headers
  static Future<Map<String, String>> _headers() async {
    final token = await TokenStorage.getToken();

    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  // GET
  static Future<dynamic> get(String endpoint) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl$endpoint'),
        headers: await _headers(),
      );

      return _handleResponse(response);
    } catch (error) {
      throw _connectionError(error);
    }
  }

  // POST
  static Future<dynamic> post(
    String endpoint,
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl$endpoint'),
        headers: await _headers(),
        body: jsonEncode(data),
      );

      return _handleResponse(response);
    } catch (error) {
      throw _connectionError(error);
    }
  }

  // PUT
  static Future<dynamic> put(String endpoint, Map<String, dynamic> data) async {
    try {
      final response = await http.put(
        Uri.parse('$_baseUrl$endpoint'),
        headers: await _headers(),
        body: jsonEncode(data),
      );

      return _handleResponse(response);
    } catch (error) {
      throw _connectionError(error);
    }
  }

  // PATCH
  static Future<dynamic> patch(
    String endpoint,
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await http.patch(
        Uri.parse('$_baseUrl$endpoint'),
        headers: await _headers(),
        body: jsonEncode(data),
      );

      return _handleResponse(response);
    } catch (error) {
      throw _connectionError(error);
    }
  }

  // DELETE
  static Future<dynamic> delete(String endpoint) async {
    try {
      final response = await http.delete(
        Uri.parse('$_baseUrl$endpoint'),
        headers: await _headers(),
      );

      return _handleResponse(response);
    } catch (error) {
      throw _connectionError(error);
    }
  }

  // Token
  static Future<String?> getToken() async {
    return TokenStorage.getToken();
  }
}
