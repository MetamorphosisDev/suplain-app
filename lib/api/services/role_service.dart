import 'package:jwt_decoder/jwt_decoder.dart';

import '../../../core/utils/token_storage.dart';

class RoleService {
  static Map<String, dynamic>? _cachedPayload;

  static Future<Map<String, dynamic>?> getUserData() async {
    if (_cachedPayload != null) return _cachedPayload;

    try {
      final token = await TokenStorage.getToken();

      if (token == null || token.isEmpty) return null;

      if (JwtDecoder.isExpired(token)) return null;

      _cachedPayload = JwtDecoder.decode(token);

      return _cachedPayload;
    } catch (_) {
      return null;
    }
  }

  static Future<String?> getCurrentUserRole() async {
    final data = await getUserData();
    return data?['role']?.toString().toLowerCase();
  }

  static Future<String?> getCurrentUserId() async {
    final data = await getUserData();
    return data?['userId']?.toString();
  }

  static void clearCache() {
    _cachedPayload = null;
  }

  static bool isOwner(String? role) {
    return role?.toLowerCase() == 'owner';
  }

  static bool isSupplier(String? role) {
    return role?.toLowerCase() == 'supplier';
  }
}
