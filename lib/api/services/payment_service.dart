import '../client/api_client.dart';

class PaymentService {
  // Payment
  static Future<dynamic> createPayment(String orderId) async {
    return APIClient.post('/payments/$orderId', {});
  }

  static Future<dynamic> getPaymentByOrder(String orderId) async {
    return APIClient.get('/payments/$orderId');
  }
}
