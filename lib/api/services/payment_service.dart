import 'package:suplain_application/api/client/api_client.dart';
import 'package:suplain_application/core/utils/api_helpers.dart';

class PaymentService {
  static Future<dynamic> createPayment({required String orderId}) async {
    final orderIdInt = parseInt(orderId);
    if (orderIdInt <= 0) {
      throw Exception('ID pesanan tidak valid: $orderId');
    }

    return APIClient.post('/payments/$orderId', {});
  }

  static Future<dynamic> getPaymentByOrder(String orderId) async {
    return APIClient.get('/payments/$orderId');
  }

  static Future<dynamic> checkPaymentStatus(String orderId) async {
    final orderIdInt = parseInt(orderId);
    if (orderIdInt <= 0) {
      throw Exception('ID pesanan tidak valid: $orderId');
    }
    // POST bypasses the GET cache; backend queries Midtrans for the latest status.
    return APIClient.post(
      '/payments/$orderId/check-status',
      {},
      invalidateCache: false,
    );
  }

  static Future<dynamic> getPaymentsHistory() async {
    return APIClient.get('/payments');
  }

  static Future<dynamic> getPaymentMethods() async {
    return APIClient.get('/payments/methods');
  }

  static Future<dynamic> createRefund({
    required String paymentId,
    required int amount,
    String? reason,
  }) async {
    final data = <String, dynamic>{'amount': amount};
    if (reason != null) {
      data['reason'] = reason;
    }
    return APIClient.post('/refunds/$paymentId', data);
  }

  static Future<dynamic> getRefundByPayment(String paymentId) async {
    return APIClient.get('/refunds/$paymentId');
  }

  static Future<dynamic> getMyRefunds() async {
    return APIClient.get('/refunds');
  }
}
