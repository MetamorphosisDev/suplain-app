import 'package:suplain_application/api/client/api_client.dart';

class CategoriesService {
  static Future<dynamic> getAllCategories() async {
    return APIClient.get('/categories');
  }

  static Future<dynamic> getCategoryById(String id) async {
    return APIClient.get('/categories/$id');
  }
}
