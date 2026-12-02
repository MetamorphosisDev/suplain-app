import '../client/api_client.dart';
import '../models/profile_model.dart';

class ProfileApi {
  static Future<ProfileResponse> getProfile() async {
    final response = await APIClient.get('/profile');
    return ProfileResponse.fromJson(response as Map<String, dynamic>);
  }

  static Future<ProfileResponse> updateProfile(
    Map<String, dynamic> data,
  ) async {
    final response = await APIClient.put('/profile', data);
    return ProfileResponse.fromJson(response as Map<String, dynamic>);
  }

  static Future<Map<String, dynamic>> deleteProfile() async {
    final response = await APIClient.delete('/profile');
    return response as Map<String, dynamic>;
  }
}
