import '../client/api_client.dart';

class ApiBusiness {
  // Create business information.
  static Future<dynamic> createBusinessInformation(
    Map<String, dynamic> data,
  ) async {
    return APIClient.post('/business-information', data);
  }

  // Get business profiles for homepage.
  static Future<dynamic> getBusinessProfileInHome() async {
    return APIClient.get('/business-profile/home');
  }

  // Get all business profiles.
  static Future<dynamic> getAllBusinessProfiles() async {
    return APIClient.get('/business-profile');
  }

  // Get current supplier business profile.
  static Future<dynamic> getMyBusinessProfile() async {
    return APIClient.get('/business-profile/me');
  }

  // Get business profile by ID.
  static Future<dynamic> getBusinessProfileById(String id) async {
    return APIClient.get('/business-profile/$id');
  }

  // Create business profile.
  static Future<dynamic> createBusinessProfile(
    Map<String, dynamic> data,
  ) async {
    return APIClient.postMultipart('/business-profile', data);
  }

  // Update business profile.
  static Future<dynamic> updateBusinessProfile(
    String id,
    Map<String, dynamic> data,
  ) async {
    return APIClient.putMultipart('/business-profile/$id', data);
  }

  // Delete business profile.
  static Future<dynamic> deleteBusinessProfile(String id) async {
    return APIClient.delete('/business-profile/$id');
  }
}
