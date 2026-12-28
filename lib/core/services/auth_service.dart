import 'package:google_sign_in/google_sign_in.dart';

import '../../app/env.dart';

/// Result of a successful sign-in — the contract the rest of the app
/// consumes. The underlying [GoogleSignInAccount] stays internal so
/// nothing leaks the package-specific type.
class AuthResult {
  const AuthResult({
    required this.userId,
    required this.email,
    required this.displayName,
    this.photoUrl,
    required this.accessToken,
  });

  /// Stable Google user ID. Useful as a cache key if we ever need it.
  final String userId;

  final String email;

  /// Fallback is the email's local part when Google doesn't return a
  /// display name.
  final String displayName;

  final String? photoUrl;

  /// Bearer token for Google Sheets API calls. Expires after ~1 hour —
  /// call [AuthService.getAccessToken] again to refresh.
  final String accessToken;
}

/// Synchronous, token-free user profile snapshot. Derived from the
/// currently signed-in [GoogleSignInAccount]. Used by UI (profile
/// header, settings card) without forcing a token refresh.
class AuthUserInfo {
  const AuthUserInfo({
    required this.userId,
    required this.email,
    required this.displayName,
    this.photoUrl,
  });

  final String userId;
  final String email;
  final String displayName;
  final String? photoUrl;

  /// First word of [displayName] — for compact greetings.
  String get firstName {
    final t = displayName.trim();
    if (t.isEmpty) return email.split('@').first;
    return t.split(RegExp(r'\s+')).first;
  }

  /// Two-letter initials for avatar fallbacks.
  String get initials {
    final t = displayName.trim();
    if (t.isEmpty) return '?';
    final parts = t.split(RegExp(r'\s+'));
    if (parts.length >= 2 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return t[0].toUpperCase();
  }
}

/// Typed failure — carries a short machine-readable [code] so callers
/// can branch without string matching on [message].
class AuthException implements Exception {
  const AuthException(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() => 'AuthException(${code ?? 'unknown'}): $message';
}

/// Google Sign-In wrapper for the direct-Sheets-API architecture.
///
/// Scope: only [driveFileScope]. The app creates its own spreadsheet
/// under `drive.file` — no broad access to the user's Drive.
///
/// Typical lifecycle:
/// ```dart
/// await AuthService.instance.initialize();          // once, at startup
/// final silent = await AuthService.instance.trySilentSignIn();
/// final result = silent ?? await AuthService.instance.signIn();
/// ```
class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  /// The only scope the app requests. `drive.file` = per-file access for
  /// files the app creates. Sufficient for `spreadsheets.create` and for
  /// reading/writing that spreadsheet afterwards.
  static const List<String> driveFileScope = [
    'https://www.googleapis.com/auth/drive.file',
  ];

  bool _initialized = false;
  GoogleSignInAccount? _account;

  /// Whether [initialize] has been called successfully.
  bool get isInitialized => _initialized;

  /// Whether a user is currently signed in (cached account present).
  bool get isSignedIn => _account != null;

  String? get currentEmail => _account?.email;

    /// Synchronous snapshot of the signed-in user. Returns null when not
  /// signed in. Reads from the cached `_account` — no async token call.
  AuthUserInfo? get currentUser {
    final account = _account;
    if (account == null) return null;
    return AuthUserInfo(
      userId: account.id,
      email: account.email,
      displayName: (account.displayName?.isNotEmpty == true)
          ? account.displayName!
          : account.email.split('@').first,
      photoUrl: account.photoUrl,
    );
  }

  /// Must be called once before any other method. Reads the Web OAuth
  /// client ID from [AppEnv] and configures GoogleSignIn with it as the
  /// `serverClientId` (required on Android to mint access tokens).
  ///
  /// Throws [AuthException] if `GOOGLE_WEB_CLIENT_ID` wasn't passed at
  /// build time (`--dart-define-from-file=env.json`).
  Future<void> initialize() async {
    if (_initialized) return;

    final clientId = AppEnv.googleWebClientId;
    if (clientId == null) {
      throw const AuthException(
        'GOOGLE_WEB_CLIENT_ID is not configured. '
        'Run with --dart-define-from-file=env.json.',
        code: 'missing_client_id',
      );
    }

    await GoogleSignIn.instance.initialize(serverClientId: clientId);
    _initialized = true;
  }

    /// Attempts a silent sign-in using any prior session. Returns the
  /// user info when a session exists, or `null` otherwise. **No token
  /// fetch** — [getAccessToken] is called lazily when an API request
  /// actually needs one.
  ///
  /// Never throws — any failure degrades to `null`.
  Future<AuthUserInfo?> trySilentSignIn() async {
    if (!_initialized) return null;

    try {
      final account = await GoogleSignIn.instance
          .attemptLightweightAuthentication();
      if (account == null) return null;

      _account = account;
      return currentUser;
    } catch (_) {
      _account = null;
      return null;
    }
  }

  /// Full sign-in — prompts the user if needed, then requests
  /// [driveFileScope] authorization. Throws [AuthException] on failure.
  ///
  /// Call [initialize] first (or use [trySilentSignIn] then [signIn]).
  Future<AuthResult> signIn() async {
    if (!_initialized) {
      await initialize();
    }

    try {
      final account = await GoogleSignIn.instance.authenticate();
      _account = account;
      final token = await _ensureAccessToken(account);
      return _toResult(account, token);
    } on GoogleSignInException catch (e) {
      _account = null;
      throw _mapGoogleException(e);
    }
  }

  /// Returns a valid access token for Google Sheets API calls.
  ///
  /// Uses the cached authorization if available; refreshes silently when
  /// possible. Throws [AuthException] when not signed in or when the
  /// token cannot be obtained (user revoked, consent screen changed,
  /// etc.) — callers should catch and route back to SetupScreen.
  Future<String> getAccessToken() async {
    final account = _account;
    if (account == null) {
      throw const AuthException('Not signed in.', code: 'not_signed_in');
    }
    return _ensureAccessToken(account);
  }

    /// Forces a token refresh by calling `authorizeScopes` directly,
  /// bypassing the cached-token shortcut. Used by `SheetsApiService` on
  /// 401 responses (token expired mid-session).
  ///
  /// Throws [AuthException] if not signed in or if Google refuses the
  /// refresh (e.g. the user revoked the app's grant in their Google
  /// Account settings).
  Future<String> forceRefreshToken() async {
    final account = _account;
    if (account == null) {
      throw const AuthException('Not signed in.', code: 'not_signed_in');
    }
    try {
      final granted = await account.authorizationClient.authorizeScopes(
        driveFileScope,
      );
      if (granted.accessToken.isEmpty) {
        throw const AuthException(
          'Refreshed token was empty.',
          code: 'no_token',
        );
      }
      return granted.accessToken;
    } on GoogleSignInException catch (e) {
      throw _mapGoogleException(e);
    }
  }

  /// Standard sign-out. Clears the in-memory account; the next launch
  /// will attempt silent sign-in and may succeed if the user's Google
  /// session is still active.
  Future<void> signOut() async {
    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {
      // Best effort.
    } finally {
      _account = null;
    }
  }

  /// Disconnect — revokes the app's grants. Next launch will not be
  /// able to sign in silently; the user must go through the full
  /// consent screen again. Used by "Disconnect & wipe local cache".
  Future<void> disconnect() async {
    try {
      await GoogleSignIn.instance.disconnect();
    } catch (_) {
      // Best effort.
    } finally {
      _account = null;
    }
  }

  // ── Internals ───────────────────────────────────────────────────

  /// Returns an access token: cached if still valid, otherwise refreshes
  /// (or prompts if the scope was never granted for this session).
    Future<String> _ensureAccessToken(GoogleSignInAccount account) async {
    final auth = account.authorizationClient;

    // 1. Try silent reuse — returns null if the scope wasn't previously
    //    authorized for this account/session.
    final existing = await auth.authorizationForScopes(driveFileScope);
    final existingToken = existing?.accessToken;
    if (existingToken != null && existingToken.isNotEmpty) {
      return existingToken;
    }

    // 2. Otherwise request authorization — refreshes silently if the
    //    scope was already granted (expired token) or prompts otherwise.
    final granted = await auth.authorizeScopes(driveFileScope);
    final token = granted.accessToken;
    if (token.isEmpty) {
      throw const AuthException(
        'Authorization succeeded but the access token was empty.',
        code: 'no_token',
      );
    }
    return token;
  }

  AuthResult _toResult(GoogleSignInAccount account, String token) {
    final email = account.email;
    final fallbackName = email.split('@').first;
    return AuthResult(
      userId: account.id,
      email: email,
      displayName: (account.displayName == null || account.displayName!.isEmpty)
          ? fallbackName
          : account.displayName!,
      photoUrl: account.photoUrl,
      accessToken: token,
    );
  }

  AuthException _mapGoogleException(GoogleSignInException e) {
    final codeStr = e.code.toString().toLowerCase();
    if (codeStr.contains('canceled') || codeStr.contains('cancelled')) {
      return const AuthException('Sign-in was canceled.', code: 'canceled');
    }
    if (codeStr.contains('uiunavailable')) {
      return const AuthException(
        'Google Play Services is unavailable or out of date.',
        code: 'ui_unavailable',
      );
    }
    if (codeStr.contains('clientconfiguration') ||
        codeStr.contains('providerconfiguration')) {
      return AuthException(
        'OAuth client is misconfigured. Check GOOGLE_WEB_CLIENT_ID '
        'and your Android SHA-1 registration.',
        code: 'client_config',
      );
    }
    return AuthException(e.description ?? 'Sign-in failed.', code: codeStr);
  }
}
