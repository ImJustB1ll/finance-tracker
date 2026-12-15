import 'package:intl/intl.dart';

/// Central USD formatting so every figure shares tabular typography.
class Money {
  Money._();

  static final NumberFormat _format = NumberFormat.currency(
    locale: 'en_US',
    symbol: '\$',
    decimalDigits: 2,
  );

  static final NumberFormat _whole = NumberFormat.currency(
    locale: 'en_US',
    symbol: '\$',
    decimalDigits: 0,
  );

  /// `$24,850.42`
  static String format(num amount) => _format.format(amount);

  /// `$4,120`
  static String formatWhole(num amount) => _whole.format(amount);
}