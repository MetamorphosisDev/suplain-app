import '../client/api_client.dart';

class ProductService {
  static Future<dynamic> getAllProducts() async {
    return APIClient.get('/products');
  }

  static Future<dynamic> getProductsByCategory(String categoryId) async {
    return APIClient.get('/products/category/$categoryId');
  }

  static Future<dynamic> getProductsBySupplier(String supplierId) async {
    return APIClient.get('/products/supplier/$supplierId');
  }

  static Future<dynamic> getProductById(String code) async {
    return APIClient.get('/products/$code');
  }

  static Future<dynamic> getMyProducts() async {
    return APIClient.get('/products/my');
  }

  static Future<dynamic> createProduct(Map<String, dynamic> data) async {
    return APIClient.post('/products', data);
  }

  static Future<dynamic> updateProduct(
    String code,
    Map<String, dynamic> data,
  ) async {
    return APIClient.put('/products/$code', data);
  }

  static Future<dynamic> updateProductStock(
    String code,
    Map<String, dynamic> data,
  ) async {
    return APIClient.patch('/products/$code/stock', data);
  }

  static Future<dynamic> deleteProduct(String code) async {
    return APIClient.delete('/products/$code');
  }
}
