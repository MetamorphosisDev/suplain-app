class NumberFormat {
  static String formatStock(dynamic value) {
    final number = double.tryParse(value.toString());

    if (number == null) return value.toString();

    return number
        .toStringAsFixed(3)
        .replaceAll(RegExp(r'0+$'), '')
        .replaceAll(RegExp(r'\.$'), '')
        .replaceAll('.', ',');
  }

  static String rupiahFormat(dynamic value) {
    final number = double.tryParse(value.toString()) ?? 0;

    final formatted = number.toStringAsFixed(0);
    final result = formatted.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );

    return 'Rp $result';
  }
}
