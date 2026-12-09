import 'package:suplain_application/api/client/api_client.dart';

class ApiBusiness {
  static Future<dynamic> createBusinessInformation(
    Map<String, dynamic> data,
  ) async {
    return APIClient.post('/business-information', data);
  }

  static Future<dynamic> getBusinessProfileInHome() async {
    return APIClient.get('/business-profile/home');
  }

  static Future<dynamic> getAllBusinessProfiles() async {
    return APIClient.get('/business-profile');
  }

  static Future<dynamic> getMyBusinessProfile() async {
    return APIClient.get('/business-profile/me');
  }

  static Future<dynamic> getBusinessProfileById(String id) async {
    return APIClient.get('/business-profile/$id');
  }

  static Future<dynamic> getBusinessProfileBySupplierId(
    String supplierId,
  ) async {
    return APIClient.get('/business-profile/supplier/$supplierId');
  }

  static Future<dynamic> createBusinessProfile(
    Map<String, dynamic> data,
  ) async {
    return APIClient.postMultipart('/business-profile', data);
  }

  static Future<dynamic> updateBusinessProfile(
    String id,
    Map<String, dynamic> data,
  ) async {
    return APIClient.putMultipart('/business-profile/$id', data);
  }

  static Future<dynamic> deleteBusinessProfile(String id) async {
    return APIClient.delete('/business-profile/$id');
  }
}
