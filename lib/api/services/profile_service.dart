import 'package:suplain_application/api/client/api_client.dart';

class ProfileApi {
  static Future<Map<String, dynamic>> getProfile() async {
    return await APIClient.get('/profile');
  }

  static Future<Map<String, dynamic>> updateProfile(
    Map<String, dynamic> data,
  ) async {
    return await APIClient.put('/profile', data);
  }

  static Future<Map<String, dynamic>> deleteProfile() async {
    return await APIClient.delete('/profile');
  }
}
