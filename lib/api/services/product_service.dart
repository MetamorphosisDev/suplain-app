import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';

import 'package:suplain_application/api/client/api_client.dart';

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

  static Future<Map<String, dynamic>> _prepareData(
    Map<String, dynamic> data,
  ) async {
    final result = Map<String, dynamic>.from(data);
    final image = result['image'];

    if (image is XFile) {
      result['image'] = await MultipartFile.fromFile(
        image.path,
        filename: image.name,
      );
    } else if (image is String) {
      result.remove('image');
    }

    return result;
  }

  static Future<dynamic> createProduct(Map<String, dynamic> data) async {
    final preparedData = await _prepareData(data);

    if (preparedData['image'] is MultipartFile) {
      return APIClient.postMultipart('/products', preparedData);
    }

    return APIClient.post('/products', preparedData);
  }

  static Future<dynamic> updateProduct(
    String code,
    Map<String, dynamic> data,
  ) async {
    final preparedData = await _prepareData(data);

    if (preparedData['image'] is MultipartFile) {
      return APIClient.putMultipart('/products/$code', preparedData);
    }

    return APIClient.put('/products/$code', preparedData);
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
