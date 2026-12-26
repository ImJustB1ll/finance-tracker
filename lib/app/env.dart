/// Compile-time environment configuration.
///
/// Values come from `String.fromEnvironment`, i.e. `--dart-define` or
/// `--dart-define-from-file=env.json`. Both mechanisms bake the value into
/// the compiled artifact — treat them as build config, not a vault.
///
/// Only [googleWebClientId] is read here. It is a **public identifier**
/// (appears in every OAuth request URL) — safe to have in env but not a
/// secret. All sensitive material (the OAuth access token, the spreadsheet
/// ID) lives in `flutter_secure_storage` at runtime.
///
/// Usage:
///   flutter run --dart-define-from-file=env.json
///
/// `env.json` is gitignored. Copy `env.example.json` → `env.json` and fill
/// in your Web OAuth client ID from Google Cloud Console.
class AppEnv {
  AppEnv._();

  static const String _googleWebClientId = String.fromEnvironment(
    'GOOGLE_WEB_CLIENT_ID',
    defaultValue: '',
  );

  /// Web OAuth 2.0 client ID for `google_sign_in` v7 `serverClientId`.
  /// Returns `null` when not configured — AuthService should surface a
  /// clear error in that case.
  static String? get googleWebClientId =>
      _googleWebClientId.isEmpty ? null : _googleWebClientId;
}
