import '../../../core/utils/token_storage.dart';
import '../client/api_client.dart';

class AuthService {
  static Future<dynamic> login(Map<String, dynamic> data) async {
    final response = await APIClient.post('/auth/login', data);

    final token = response['data']['token'];

    await APIClient.clearCache();
    await TokenStorage.saveToken(token);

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
