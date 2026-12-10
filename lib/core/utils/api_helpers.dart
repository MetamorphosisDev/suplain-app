/// Shared API response parsing utilities.
library;

/// Parses an API response into a List: a direct list, or one wrapped in 'data' (list or single map).
List<dynamic> parseListResponse(dynamic response) {
  if (response is List) return response;

  if (response is Map) {
    final data = response['data'];
    if (data is List) return data;
    if (data is Map) return [data];
  }

  return const [];
}

/// Parses a dynamic value to double; null or invalid input returns 0.0.
double parseNum(dynamic value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0.0;
  return 0.0;
}

int parseInt(dynamic value) {
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}

String parseString(dynamic value, {String fallback = ''}) {
  if (value == null) return fallback;
  return value.toString();
}

/// Safely gets a string value from a map.
String getString(
  Map<dynamic, dynamic> map,
  String key, {
  String fallback = '',
}) {
  final value = map[key];
  if (value == null) return fallback;
  return value.toString();
}

/// True for a non-empty string; safe on null map values, unlike map['x']?.toString().isNotEmpty.
bool isPresent(dynamic value) {
  final s = value?.toString();
  return s != null && s.isNotEmpty;
}

/// Safely gets a bool value from a map.
bool getBool(Map<dynamic, dynamic> map, String key, {bool fallback = false}) {
  final value = map[key];
  if (value is bool) return value;
  if (value is String) return value.toLowerCase() == 'true';
  if (value is num) return value != 0;
  return fallback;
}

/// Formats a date string to English-language numeric format (dd/MM/yyyy).
String formatDateDisplay(dynamic dateValue) {
  if (dateValue == null) return '-';
  try {
    final date = DateTime.parse(dateValue.toString());
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  } catch (_) {
    return dateValue.toString();
  }
}

/// Formats a date string to English-language numeric format with time (dd/MM/yyyy HH:mm).
String formatDateTimeDisplay(dynamic dateValue) {
  if (dateValue == null) return '-';
  try {
    final date = DateTime.parse(dateValue.toString());
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year} '
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  } catch (_) {
    return dateValue.toString();
  }
}

/// Order status display labels.
const Map<String, String> orderStatusLabels = {
  'pending': "Awaiting Confirmation",
  'confirmed': "Confirmed",
  'rejected': "Rejected",
  'completed': "Completed",
  'cancelled': "Cancelled",
};

const Map<String, int> orderStatusColorValues = {
  'pending': 0xFFF2B544, // accent
  'confirmed': 0xFF0F8B78, // secondary
  'rejected': 0xFFCB4D4D, // error
  'completed': 0xFF075E54, // primary
  'cancelled': 0xFF64716C, // textSecondary
};

/// Returns the display label for an order status.
String getOrderStatusLabel(String? status) {
  return orderStatusLabels[status?.toLowerCase() ?? ''] ??
      (status ?? "Unknown");
}

int getOrderStatusColorValue(String? status) {
  return orderStatusColorValues[status?.toLowerCase() ?? ''] ?? 0xFF64716C;
}

/// Payment status display labels.
const Map<String, String> paymentStatusLabels = {
  'paid': "Paid",
  'pending': "Awaiting Payment",
  'failed': "Failed",
  'expired': "Expired",
};

/// Returns the display label for a payment status.
String getPaymentStatusLabel(String? status) {
  return paymentStatusLabels[status?.toLowerCase() ?? ''] ?? (status ?? '-');
}

/// Maps a caught exception to a concise user-facing error message; raw technical details are never shown to users.
String friendlyErrorMessage(Object? error) {
  if (error == null) return 'An error occurred. Please try again.';

  // Strip the "Exception: " type prefix so we can match the actual payload.
  var payload = error.toString();
  const prefix = 'Exception: ';
  if (payload.startsWith(prefix)) {
    payload = payload.substring(prefix.length);
  }

  // Network / connectivity problems.
  if (payload.contains('SocketException') ||
      payload.contains('HandshakeException') ||
      payload.contains('Failed host lookup') ||
      payload.contains('Network is unreachable')) {
    return 'Check your internet connection and try again.';
  }

  // Timeout.
  if (payload.contains('TimeoutException') ||
      payload.contains('timed out') ||
      payload.contains('timeout')) {
    return 'Request timed out. Please try again.';
  }

  // HTTP status-code errors surfaced by Dio.
  final isDioBadResponse =
      payload.contains('DioException [bad response]') ||
      payload.contains('DioException [connection error]');
  final isAuthExpired =
      payload.contains('status code 401') ||
      payload.contains('status code 403') ||
      payload.contains('Authentication token is missing') ||
      payload.contains('Invalid or expired authentication token');

  if (isDioBadResponse || isAuthExpired) {
    if (isAuthExpired) {
      return 'Your session has expired. Please sign in again.';
    }
    return 'Failed to load data. Please try again.';
  }

  // Keep short clean user-facing strings; anything technical falls back to the generic message.
  const technicalMarkers = <String>[
    'DioException',
    'Invalid argument',
    'RangeError',
    'LateInitializationError',
    'NoSuchMethodError',
    'http://',
    'https://',
    'Stack trace',
  ];

  final isCleanUserFacing =
      payload.length <= 500 && !technicalMarkers.any(payload.contains);

  if (isCleanUserFacing) return payload;

  return 'An error occurred. Please try again.';
}

/// User role constants.
class UserRoles {
  static const String owner = 'owner';
  static const String supplier = 'supplier';

  static bool isOwner(String? role) => role?.toLowerCase() == owner;
  static bool isSupplier(String? role) => role?.toLowerCase() == supplier;

  static String getDisplayName(String? role) {
    switch (role?.toLowerCase()) {
      case owner:
        return "Owner";
      case supplier:
        return "Supplier";
      default:
        return 'Unknown';
    }
  }
}
