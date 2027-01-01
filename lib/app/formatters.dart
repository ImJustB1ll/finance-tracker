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
    /// Parses a user-typed amount string in the **current display
  /// currency** and returns the canonical **IDR** value.
  ///
  /// Handles mixed input conventions:
  /// - IDR whole numbers with dot thousands: `100.000`, `1.000.000`
  /// - IDR with decimal comma: `500,50`
  /// - USD with decimals: `10.50`, `1,234.56`
  /// - Mixed locales: `1.234,56` (id_ID) or `1,234.56` (en_US)
  ///
  /// Returns 0 on empty / unparseable / non-finite input.
  static double parseInput(String raw) {
    var cleaned = raw.trim();
    if (cleaned.isEmpty) return 0;

    // Strip everything except digits, dot, comma (drops "Rp", "$", spaces).
    cleaned = cleaned.replaceAll(RegExp(r'[^0-9.,]'), '');
    if (cleaned.isEmpty) return 0;

    final hasDot = cleaned.contains('.');
    final hasComma = cleaned.contains(',');

    if (hasDot && hasComma) {
      // Both separators — whichever is last is decimal.
      if (cleaned.lastIndexOf(',') > cleaned.lastIndexOf('.')) {
        // "1.234,56" — id_ID: dot thousands, comma decimal
        cleaned = cleaned.replaceAll('.', '').replaceAll(',', '.');
      } else {
        // "1,234.56" — en_US: comma thousands, dot decimal
        cleaned = cleaned.replaceAll(',', '');
      }
    } else if (hasComma) {
      final parts = cleaned.split(',');
      if (parts.length == 2 && parts[1].length <= 2) {
        // "500,50" or "5,5" — comma decimal
        cleaned = cleaned.replaceAll(',', '.');
      } else {
        // "1,234" or "1,234,567" — comma thousands
        cleaned = cleaned.replaceAll(',', '');
      }
    } else if (hasDot && isIdr) {
      // IDR mode with dot — could be thousands separator.
      final parts = cleaned.split('.');
      if (parts.length > 1 && parts.sublist(1).every((p) => p.length == 3)) {
        // "100.000", "1.000.000" — dot thousands
        cleaned = cleaned.replaceAll('.', '');
      }
      // else: keep dot as decimal (e.g. "5.5")
    }
    // else: no separators, or USD with dot decimal — use as-is

    final display = double.tryParse(cleaned);
    if (display == null || !display.isFinite) return 0;

    return isIdr ? display : display * idrPerUsd;
  }

  /// Same as [parseInput] but returns `null` on empty input. Used by
  /// forms where blank means "no value" (e.g. savings target, optional).
  static double? parseInputOrNull(String raw) {
    if (raw.trim().isEmpty) return null;
    return parseInput(raw);
  }

  /// Formats an IDR value as a plain numeric string for pre-filling a
  /// text field — no separators, no symbol, in the current display
  /// currency.
  ///
  /// - IDR: whole units ("100000")
  /// - USD: up to 4 decimals, trailing zeros trimmed ("6.25", "3.125", "10")
  ///
  /// Uses 4 decimals in USD so `50000 IDR → 3.125 USD → 50000 IDR`
  /// roundtrips exactly — avoids the "edit without change" drift that
  /// `toStringAsFixed(2)` causes on fractional USD values.
  static String toDisplayInput(double idrValue) {
    if (isIdr) return idrValue.toStringAsFixed(0);
    final display = idrValue / idrPerUsd;
    final s = display.toStringAsFixed(4);
    return s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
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
