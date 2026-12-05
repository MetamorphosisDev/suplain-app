/// Shared API response parsing utilities.
///
/// Consolidates duplicated parsing logic from multiple files.
library;

/// Parses an API response into a List&lt;dynamic&gt;.
///
/// Handles common response shapes:
/// - Direct list: `[{...}, {...}]`
/// - Wrapped in 'data': `{'data': [{...}, {...}]}`
/// - Wrapped in 'data' as map: `{'data': {...}}` (single item)
List<dynamic> parseListResponse(dynamic response) {
  if (response is List) return response;

  if (response is Map) {
    final data = response['data'];
    if (data is List) return data;
    if (data is Map) return [data];
  }

  return const [];
}

/// Parses a dynamic value to double.
///
/// Handles:
/// - int, double → returns as double
/// - String numeric → parses to double
/// - null/invalid → returns 0.0
double parseNum(dynamic value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0.0;
  return 0.0;
}

/// Parses a dynamic value to int.
int parseInt(dynamic value) {
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}

/// Parses a dynamic value to String.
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

/// Returns true when [value] is a non-null, non-empty string.
///
/// Safe for dynamic/null map values: `map['x']?.toString().isNotEmpty` crashes
/// when the value is `null`, whereas `isPresent(map['x'])` does not.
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

/// Formats a date string to Indonesian format (dd/MM/yyyy).
String formatDateIndonesian(dynamic dateValue) {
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

/// Formats a date string to Indonesian format with time (dd/MM/yyyy HH:mm).
String formatDateTimeIndonesian(dynamic dateValue) {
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

/// Order status labels in Indonesian.
const Map<String, String> orderStatusLabels = {
  'pending': 'Menunggu Konfirmasi',
  'confirmed': 'Dikonfirmasi',
  'rejected': 'Ditolak',
  'completed': 'Selesai',
  'cancelled': 'Dibatalkan',
};

/// Order status colors.
const Map<String, int> orderStatusColorValues = {
  'pending': 0xFFF2B544, // accent
  'confirmed': 0xFF0F8B78, // secondary
  'rejected': 0xFFCB4D4D, // error
  'completed': 0xFF075E54, // primary
  'cancelled': 0xFF64716C, // textSecondary
};

/// Returns the Indonesian label for an order status.
String getOrderStatusLabel(String? status) {
  return orderStatusLabels[status?.toLowerCase() ?? ''] ??
      (status ?? 'Tidak diketahui');
}

/// Returns the color value for an order status.
int getOrderStatusColorValue(String? status) {
  return orderStatusColorValues[status?.toLowerCase() ?? ''] ?? 0xFF64716C;
}

/// Payment status labels in Indonesian.
const Map<String, String> paymentStatusLabels = {
  'paid': 'Lunas',
  'pending': 'Menunggu Pembayaran',
  'failed': 'Gagal',
  'expired': 'Kadaluarsa',
};

/// Returns the Indonesian label for a payment status.
String getPaymentStatusLabel(String? status) {
  return paymentStatusLabels[status?.toLowerCase() ?? ''] ?? (status ?? '-');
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
        return 'Owner';
      case supplier:
        return 'Supplier';
      default:
        return 'Unknown';
    }
  }
}
