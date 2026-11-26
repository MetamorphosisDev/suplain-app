import '../client/api_client.dart';

class ProfileApi {
  static Future<dynamic> getProfile() async {
    return APIClient.get('/profile');
  }

  static Future<dynamic> updateProfile(Map<String, dynamic> data) async {
    return APIClient.put('/profile', data);
  }

  static Future<dynamic> deleteProfile() async {
    return APIClient.delete('/profile');
  }
}
