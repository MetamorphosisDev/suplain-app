import 'package:suplain_application/core/utils/token_storage.dart';
import 'package:suplain_application/api/client/api_client.dart';

class AuthService {
  static Future<dynamic> login(Map<String, dynamic> data) async {
    await APIClient.clearCache();

    final response = await APIClient.post('/auth/login', data);

    final token = response['data']['token'];

    await TokenStorage.saveToken(token);

    await APIClient.clearCache();

    return response;
  }

  static Future<dynamic> register(Map<String, dynamic> data) async {
    return await APIClient.post('/auth/register', data);
  }

  static Future<void> logout() async {
    await TokenStorage.deleteToken();

    await APIClient.clearCache();
  }
}
