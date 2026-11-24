import '../client/api_client.dart';

class CategoriesService {
  static Future<dynamic> getAllCategories() async {
    return APIClient.get('/product-units');
  }

  static Future<dynamic> getCategoryById(String id) async {
    return APIClient.get('/product-units/$id');
  }
}
