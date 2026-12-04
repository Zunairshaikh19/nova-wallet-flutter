import 'package:intl/intl.dart';

abstract final class Formatters {
  static final _currency = NumberFormat.currency(symbol: r'$', decimalDigits: 2);
  static final _compact = NumberFormat.compactCurrency(symbol: r'$');

  static String currency(double value) => _currency.format(value);
  static String compact(double value) => _compact.format(value);

  static String signedCurrency(double value) =>
      '${value >= 0 ? '+' : '-'}${_currency.format(value.abs())}';

  static String dayLabel(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(date.year, date.month, date.day);
    final diff = today.difference(day).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return DateFormat('EEE, d MMM').format(date);
  }

  static String time(DateTime date) => DateFormat('h:mm a').format(date);
}
