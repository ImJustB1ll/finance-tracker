import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

enum AppCurrency { idr, usd }

/// Default IDR for the Indonesian target market.
/// Settings will flip this notifier; app.dart rebuilds the tree.
final ValueNotifier<AppCurrency> appCurrency = ValueNotifier<AppCurrency>(
  AppCurrency.idr,
);

class Money {
  Money._();

  /// Mock conversion rate for display preview when USD is selected.
  static const double idrPerUsd = 16000;

  static AppCurrency get currency => appCurrency.value;

  static bool get isIdr => currency == AppCurrency.idr;

  static String get locale => isIdr ? 'id_ID' : 'en_US';

  static double _toDisplay(num amountIdr) {
    if (isIdr) return amountIdr.toDouble();
    return amountIdr / idrPerUsd;
  }

  /// `Rp 24.850.420` (IDR, 0 decimals) / `$1,553.15` (USD, 2 decimals)
  static String format(num amountIdr) {
    final formatter = NumberFormat.currency(
      locale: locale,
      symbol: isIdr ? 'Rp ' : '\$',
      decimalDigits: isIdr ? 0 : 2,
    );
    return formatter.format(_toDisplay(amountIdr));
  }

  /// Whole display for budgets / totals.
  static String formatWhole(num amountIdr) {
    final formatter = NumberFormat.currency(
      locale: locale,
      symbol: isIdr ? 'Rp ' : '\$',
      decimalDigits: isIdr ? 0 : 0,
    );
    return formatter.format(_toDisplay(amountIdr));
  }
}

class Dates {
  Dates._();

  static String get locale => Money.locale;

  static String short(DateTime date) =>
      DateFormat('d MMM', locale).format(date);

  static String monthYear(DateTime date) =>
      DateFormat('MMMM yyyy', locale).format(date);

  static String fullDate(DateTime date) =>
      DateFormat('EEEE, d MMMM yyyy', locale).format(date);

  static String time(DateTime date) => DateFormat('HH:mm', locale).format(date);
}
