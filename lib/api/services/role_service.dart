import 'package:jwt_decoder/jwt_decoder.dart';

import 'package:suplain_application/core/utils/token_storage.dart';

class RoleService {
  static Future<Map<String, dynamic>?> getUserData() async {
    try {
      final token = await TokenStorage.getToken();

      if (token == null || token.isEmpty) return null;

      if (JwtDecoder.isExpired(token)) return null;

      return JwtDecoder.decode(token);
    } catch (_) {
      return null;
    }
  }

  static Future<String?> getCurrentUserRole() async {
    final data = await getUserData();
    final role = data?['role']?.toString().toLowerCase();

    if (role == 'owner' || role == 'supplier') {
      return role;
    }

    return null;
  }

  static Future<String?> getCurrentUserId() async {
    final data = await getUserData();
    return data?['userId']?.toString();
  }

  static bool isOwner(String? role) {
    return role?.toLowerCase() == 'owner';
  }

  static bool isSupplier(String? role) {
    return role?.toLowerCase() == 'supplier';
  }
}
