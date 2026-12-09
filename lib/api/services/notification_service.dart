import 'package:suplain_application/api/client/api_client.dart';

class NotificationService {
  static Future<dynamic> getMyNotifications() async {
    return APIClient.get('/notifications');
  }

  static Future<dynamic> getMyNotificationById(String id) async {
    return APIClient.get('/notifications/$id');
  }
}
