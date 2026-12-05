class NumberFormat {
  /// Safely parses a user-entered price/quantity string into a `double`.
  ///
  /// The product forms use [TextInputType.number], which does not emit
  /// thousands separators, so the input is plain digits (optionally with a
  /// decimal point). This helper tolerates stray `,` grouping characters and
  /// never throws, returning 0.0 for empty or non-numeric input.
  static double parseNumericInput(dynamic raw) {
    final s = (raw?.toString() ?? '').trim();
    if (s.isEmpty) return 0.0;
    return double.tryParse(s.replaceAll(',', '')) ?? 0.0;
  }

  /// Formats a decimal number for display (stock, quantity, measurements).
  ///
  /// Rules:
  /// - Use `.` as thousands separator
  /// - Use `,` as decimal separator
  /// - Remove unnecessary trailing decimal zeros
  /// - Do not show decimal separator for integer values
  /// - Preserve meaningful decimal precision
  ///
  /// Examples:
  ///   5.000     → "5"
  ///   5.500     → "5,5"
  ///   5.250     → "5,25"
  ///   5.125     → "5,125"
  ///   10.750    → "10,75"
  ///   0.500     → "0,5"
  ///   0.050     → "0,05"
  ///   0.005     → "0,005"
  ///   1500.000  → "1.500"
  ///   1500.500  → "1.500,5"
  ///   -5.500    → "-5,5"
  static String formatDecimal(dynamic value) {
    final number = double.tryParse(value?.toString() ?? '');

    if (number == null) return value?.toString() ?? '';

    // Handle special cases
    if (number.isNaN || number.isInfinite) return value.toString();

    final isNegative = number < 0;
    final absNumber = number.abs();

    // Convert to string with full precision to avoid losing decimals
    final fullStr = absNumber.toString();

    // Split into integer and decimal parts
    final parts = fullStr.split('.');
    final integerPart = parts[0];
    final decimalPart = parts.length > 1 ? parts[1] : '';

    // Add thousands separators to integer part
    final formattedInteger = _addThousandsSeparators(integerPart);

    // Build result
    String result;
    if (decimalPart.isEmpty || decimalPart == '0') {
      result = formattedInteger;
    } else {
      // Remove trailing zeros from decimal part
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

  /// Formats a number as Indonesian Rupiah currency.
  ///
  /// Rules:
  /// - Use `Rp` prefix
  /// - Use `.` as thousands separator
  /// - No decimal places for ordinary Rupiah amounts
  /// - Handle negative values
  ///
  /// Examples:
  ///   5000      → "Rp 5.000"
  ///   1500000   → "Rp 1.500.000"
  ///   -10000    → "-Rp 10.000"
  static String rupiahFormat(dynamic value) {
    final number = double.tryParse(value?.toString() ?? '');

    if (number == null) return 'Rp 0';

    // Handle special cases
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
