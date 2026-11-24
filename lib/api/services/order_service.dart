import '../client/api_client.dart';

class OrderService {
  // Orders
  static Future<dynamic> getOrders() async {
    return APIClient.get('/orders');
  }

  static Future<dynamic> getOrderById(String id) async {
    return APIClient.get('/orders/$id');
  }

  static Future<dynamic> createOrder(Map<String, dynamic> data) async {
    return APIClient.post('/orders', data);
  }

  static Future<dynamic> updateOrderStatus(
    String id,
    Map<String, dynamic> data,
  ) async {
    return APIClient.patch('/orders/$id/status', data);
  }

  static Future<dynamic> updateOrderNotes(
    String id,
    Map<String, dynamic> data,
  ) async {
    return APIClient.patch('/orders/$id/notes', data);
  }

  static Future<dynamic> cancelOrder(String id) async {
    return APIClient.patch('/orders/$id/cancel', {});
  }

  // Order items
  static Future<dynamic> getOrderItems(String id) async {
    return APIClient.get('/orders/$id/items');
  }

  static Future<dynamic> createOrderItems(
    String id,
    Map<String, dynamic> data,
  ) async {
    return APIClient.post('/orders/$id/items', data);
  }

  static Future<dynamic> updateOrderItem(
    String itemId,
    Map<String, dynamic> data,
  ) async {
    return APIClient.patch('/orders/items/$itemId', data);
  }

  static Future<dynamic> deleteOrderItem(String itemId) async {
    return APIClient.delete('/orders/items/$itemId');
  }

  // Order status history
  static Future<dynamic> getOrderStatusHistories(String id) async {
    return APIClient.get('/orders/$id/status-history');
  }
}
