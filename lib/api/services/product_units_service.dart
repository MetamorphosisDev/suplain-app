import '../client/api_client.dart';

class ProductunitsService {
  static Future<dynamic> getAllProductUnits() async {
    return APIClient.get('/product-units');
  }

  static Future<dynamic> getProductUnitById(String id) async {
    return APIClient.get('/product-units/$id');
  }
}
