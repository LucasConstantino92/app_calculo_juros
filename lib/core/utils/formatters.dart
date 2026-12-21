class AppFormatters {
  const AppFormatters._();

  static String currency(double value) {
    final isNegative = value < 0;
    final absValue = value.abs();
    final fixed = absValue.toStringAsFixed(2);
    final parts = fixed.split('.');
    final integerPart = parts[0];
    final decimalPart = parts[1];

    final buffer = StringBuffer();
    for (int i = 0; i < integerPart.length; i++) {
      final reverseIndex = integerPart.length - i;
      buffer.write(integerPart[i]);
      if (reverseIndex > 1 && reverseIndex % 3 == 1) {
        buffer.write('.');
      }
    }

    final prefix = isNegative ? '-R\$ ' : 'R\$ ';
    return '$prefix${buffer.toString()},$decimalPart';
  }

  static String number(double value, {int decimals = 2}) {
    return value.toStringAsFixed(decimals).replaceAll('.', ',');
  }

  static String percent(double value, {int decimals = 2}) {
    return '${number(value, decimals: decimals)}%';
  }

  static String date(DateTime value) {
    final day = value.day.toString().padLeft(2, '0');
    final month = value.month.toString().padLeft(2, '0');
    final year = value.year.toString().padLeft(4, '0');
    return '$day/$month/$year';
  }

  static double? parseDouble(String raw) {
    final cleaned = raw
        .trim()
        .replaceAll('R\$', '')
        .replaceAll('%', '')
        .replaceAll(' ', '');
    if (cleaned.isEmpty) return null;

    if (cleaned.contains(',') && cleaned.contains('.')) {
      final normalized = cleaned.replaceAll('.', '').replaceAll(',', '.');
      return double.tryParse(normalized);
    }

    if (cleaned.contains(',')) {
      return double.tryParse(cleaned.replaceAll(',', '.'));
    }

    return double.tryParse(cleaned);
  }

  static int? parseInt(String raw) {
    final cleaned = raw.trim();
    if (cleaned.isEmpty) return null;
    return int.tryParse(cleaned);
  }
}
