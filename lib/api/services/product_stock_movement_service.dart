import 'package:suplain_application/api/client/api_client.dart';

class ProductStockMovementService {
  static Future<dynamic> getStockMovements() async {
    return APIClient.get('/product-stock-movements');
  }

  static Future<dynamic> getStockMovementsByProduct(String productCode) async {
    return APIClient.get('/product-stock-movements/$productCode');
  }
}
