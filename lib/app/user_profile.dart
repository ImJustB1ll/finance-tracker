/// Placeholder signed-in user until Phase 2 Google Sign-In is wired.
///
/// When `AuthService` lands, replace `kMockUser` with a notifier that
/// pulls the display name, email, and photo from the Google account.
class UserProfile {
  const UserProfile({
    required this.displayName,
    required this.email,
    this.photoUrl,
  });

  final String displayName;
  final String email;
  final String? photoUrl;

  /// First word of [displayName] — used in compact greetings ("Hello, Michael").
  String get firstName {
    final trimmed = displayName.trim();
    if (trimmed.isEmpty) return 'Pengguna';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  /// Two-letter initials for avatar fallbacks.
  String get initials {
    final trimmed = displayName.trim();
    if (trimmed.isEmpty) return '?';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length >= 2 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return trimmed[0].toUpperCase();
  }
}

const UserProfile kMockUser = UserProfile(
  displayName: 'Michael Tan',
  email: 'michael@example.com',
);
