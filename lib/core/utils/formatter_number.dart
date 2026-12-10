class NumberFormat {
  /// Parses user-entered price/quantity into a double; tolerates stray `,` grouping and never throws.
  static double parseNumericInput(dynamic raw) {
    final s = (raw?.toString() ?? '').trim();
    if (s.isEmpty) return 0.0;
    return double.tryParse(s.replaceAll(',', '')) ?? 0.0;
  }

  /// Formats a decimal with `.` thousands and `,` decimal separators, trailing zeros trimmed.
  static String formatDecimal(dynamic value) {
    final number = double.tryParse(value?.toString() ?? '');

    if (number == null) return value?.toString() ?? '';

    if (number.isNaN || number.isInfinite) return value.toString();

    final isNegative = number < 0;
    final absNumber = number.abs();

    // Convert to string with full precision to avoid losing decimals
    final fullStr = absNumber.toString();

    final parts = fullStr.split('.');
    final integerPart = parts[0];
    final decimalPart = parts.length > 1 ? parts[1] : '';

    final formattedInteger = _addThousandsSeparators(integerPart);

    String result;
    if (decimalPart.isEmpty || decimalPart == '0') {
      result = formattedInteger;
    } else {
      final trimmedDecimal = decimalPart.replaceAll(RegExp(r'0+$'), '');
      if (trimmedDecimal.isEmpty) {
        result = formattedInteger;
      } else {
        result = '$formattedInteger,$trimmedDecimal';
      }
    }

    return isNegative ? '-$result' : result;
  }

  /// Formats stock/quantity values (alias for formatDecimal for backward compatibility).
  static String formatStock(dynamic value) => formatDecimal(value);

  /// Formats a number as Indonesian rupiah currency (`Rp` prefix, `.` thousands, no decimals).
  static String rupiahFormat(dynamic value) {
    final number = double.tryParse(value?.toString() ?? '');

    if (number == null) return 'Rp 0';

    if (number.isNaN || number.isInfinite) return 'Rp 0';

    final isNegative = number < 0;
    final absNumber = number.abs();

    // Round to integer for Rupiah (no decimal places)
    final intValue = absNumber.round();
    final formatted = _addThousandsSeparators(intValue.toString());

    final prefix = isNegative ? '-Rp ' : 'Rp ';
    return '$prefix$formatted';
  }

  /// Adds thousands separators (`.`) to an integer string.
  static String _addThousandsSeparators(String integerStr) {
    final buffer = StringBuffer();
    int count = 0;

    for (int i = integerStr.length - 1; i >= 0; i--) {
      buffer.write(integerStr[i]);
      count++;
      if (count == 3 && i > 0) {
        buffer.write('.');
        count = 0;
      }
    }

    return buffer.toString().split('').reversed.join();
  }
}
