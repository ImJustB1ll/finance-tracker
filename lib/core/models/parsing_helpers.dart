library;
import 'package:intl/intl.dart';

/// Defensive parsers for values coming out of Google Sheets JSON.
///
/// Sheets cells arrive as `int`, `double`, `bool`, `Date` (serialized to
/// string by Code.gs), or `""`. These helpers normalize everything to typed
/// Dart values with safe fallbacks.

final DateFormat _dateTimeFormat = DateFormat('yyyy-MM-dd HH:mm');
final DateFormat _dateOnlyFormat = DateFormat('yyyy-MM-dd');

/// Google Sheets serial date → DateTime.
/// Sheets epochs at 1899-12-30 (day 1 = Dec 31, 1899).
DateTime _serialToDate(double serial) {
  final epoch = DateTime(1899, 12, 30);
  final wholeDays = serial.floor();
  final fractional = serial - wholeDays;
  return epoch.add(
    Duration(
      days: wholeDays,
      milliseconds: (fractional * 24 * 60 * 60 * 1000).round(),
    ),
  );
}

/// Parses a full datetime (`yyyy-MM-dd HH:mm` or ISO 8601). Falls back to
/// `DateTime.now()` only when the value is null/empty/unparseable.
DateTime parseDate(dynamic value, {DateTime? fallback}) {
  if (value == null) return fallback ?? DateTime.now();
  if (value is DateTime) return value;
  if (value is num) return _serialToDate(value.toDouble());
  final s = value.toString().trim();
  if (s.isEmpty) return fallback ?? DateTime.now();
  try {
    return DateTime.parse(s);
  } catch (_) {
    try {
      return _dateTimeFormat.parseStrict(s);
    } catch (_) {
      try {
        return _dateOnlyFormat.parseStrict(s);
      } catch (_) {
        return fallback ?? DateTime.now();
      }
    }
  }
}

/// Parses a date-only (`yyyy-MM-dd`). Returns null when blank — used for
/// optional date fields like `jatuh_tempo`.
DateTime? parseDateOnly(dynamic value) {
  if (value == null) return null;
  if (value is DateTime) return DateTime(value.year, value.month, value.day);
  if (value is num) {
    final dt = _serialToDate(value.toDouble());
    return DateTime(dt.year, dt.month, dt.day);
  }
  final s = value.toString().trim();
  if (s.isEmpty) return null;
  try {
    return _dateOnlyFormat.parseStrict(s);
  } catch (_) {
    try {
      final parsed = DateTime.parse(s);
      return DateTime(parsed.year, parsed.month, parsed.day);
    } catch (_) {
      return null;
    }
  }
}

/// Formats a DateTime for the `tanggal` column (`yyyy-MM-dd HH:mm`).
String formatDate(DateTime dt) => _dateTimeFormat.format(dt);

/// Formats a DateTime for date-only columns (`yyyy-MM-dd`).
String formatDateOnly(DateTime dt) => _dateOnlyFormat.format(dt);

/// Parses a numeric cell. Accepts int, double, numeric strings (with or
/// without comma separators). Returns [fallback] on blank/invalid.
double parseDouble(dynamic value, {double fallback = 0}) {
  if (value == null) return fallback;
  if (value is num) return value.toDouble();
  if (value is String) {
    final cleaned = value.trim().replaceAll(',', '');
    if (cleaned.isEmpty) return fallback;
    return double.tryParse(cleaned) ?? fallback;
  }
  return fallback;
}

/// Parses an optional numeric cell. Returns null on blank/invalid.
double? parseNullableDouble(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  if (value is String) {
    final cleaned = value.trim().replaceAll(',', '');
    if (cleaned.isEmpty) return null;
    return double.tryParse(cleaned);
  }
  return null;
}

/// Parses a boolean cell. Accepts bool, "TRUE"/"FALSE", "true"/"false",
/// 1/0, "Ya"/"Tidak". Blank returns [fallback].
bool parseBool(dynamic value, {bool fallback = false}) {
  if (value == null) return fallback;
  if (value is bool) return value;
  if (value is num) return value != 0;
  if (value is String) {
    final lower = value.trim().toLowerCase();
    if (lower.isEmpty) return fallback;
    if (lower == 'true' || lower == '1' || lower == 'ya' || lower == 'yes') {
      return true;
    }
    if (lower == 'false' || lower == '0' || lower == 'tidak' || lower == 'no') {
      return false;
    }
  }
  return fallback;
}

/// Returns null for null/empty-string, otherwise the string form.
String? parseNullableString(dynamic value) {
  if (value == null) return null;
  final s = value.toString().trim();
  return s.isEmpty ? null : s;
}

/// Returns "" for null, otherwise the string form.
String parseString(dynamic value) {
  if (value == null) return '';
  return value.toString();
}

/// Builds a header-keyed map from a raw Sheets row. Pads with `""` when
/// the row is shorter than [headers] — Sheets omits trailing empty
/// cells from `values.batchGet` responses, so a row like
/// `["abc", "2026-12-26"]` in a 10-column tab needs padding.
Map<String, dynamic> rowToMap(List<dynamic> row, List<String> headers) {
  final map = <String, dynamic>{};
  for (var i = 0; i < headers.length; i++) {
    map[headers[i]] = i < row.length ? row[i] : '';
  }
  return map;
}
