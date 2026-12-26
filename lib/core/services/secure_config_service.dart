import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Encrypted local configuration — currently just the connected
/// spreadsheet ID.
///
/// Only two operations touch the real platform channel:
///   - [getSpreadsheetId] / [setSpreadsheetId] — the active connection
///   - [clear] / [clearAll] — Disconnect & wipe
///
/// The service is intentionally thin: [StartupGate] and the SetupScreen
/// decide *when* to read/write; this class only handles the mechanics
/// (validation, defensive reads, encoding).
class SecureConfigService {
  SecureConfigService({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const String _kSpreadsheetId = 'spreadsheet_id';

  /// Google spreadsheet IDs are 44-char base64url-like strings.
  /// Permissive minimum (10 chars) so shorter legacy/test IDs still work,
  /// but tight enough to reject obvious garbage (`"", "abc", "test"`).
  static final RegExp _idPattern = RegExp(r'^[a-zA-Z0-9_-]{10,}$');

  final FlutterSecureStorage _storage;

  // ── Spreadsheet ID ──────────────────────────────────────────────

  /// Returns the stored spreadsheet ID, or `null` if none/invalid.
  ///
  /// On invalid format or storage read failure, returns `null` and
  /// (for invalid format) clears the corrupt value so SetupScreen can
  /// rewrite it cleanly. Never throws.
  Future<String?> getSpreadsheetId() async {
    try {
      final value = await _storage.read(key: _kSpreadsheetId);
      if (value == null || value.isEmpty) return null;
      if (!_idPattern.hasMatch(value)) {
        await _safeClear();
        return null;
      }
      return value;
    } catch (_) {
      // Keychain/Keystore unavailable, corrupted state, etc.
      return null;
    }
  }

  /// Persists a spreadsheet ID. Throws [ArgumentError] if the ID format
  /// is obviously invalid — catches programmer error early.
  Future<void> setSpreadsheetId(String id) async {
    if (!_idPattern.hasMatch(id)) {
      throw ArgumentError.value(id, 'id', 'Invalid spreadsheet ID format');
    }
    await _storage.write(key: _kSpreadsheetId, value: id);
  }

  // ── Reset ───────────────────────────────────────────────────────

  /// Removes only the spreadsheet ID. Used when the user disconnects
  /// but keeps the app installed — the next launch goes to SetupScreen.
  Future<void> clear() async {
    await _safeClear();
  }

  /// Wipes ALL secure storage keys. Used by Disconnect & wipe when you
  /// want a clean slate — future-proof if more keys are added later.
  Future<void> clearAll() async {
    try {
      await _storage.deleteAll();
    } catch (_) {
      // Nothing to do — best effort.
    }
  }

  Future<void> _safeClear() async {
    try {
      await _storage.delete(key: _kSpreadsheetId);
    } catch (_) {
      // Nothing to do — best effort.
    }
  }
}
