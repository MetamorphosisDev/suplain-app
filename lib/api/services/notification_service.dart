import '../client/api_client.dart';

class NotificationService {
  // Notifications
  static Future<dynamic> getMyNotifications() async {
    return APIClient.get('/notifications');
  }

  static Future<dynamic> getMyNotificationById(String id) async {
    return APIClient.get('/notifications/$id');
  }
}
