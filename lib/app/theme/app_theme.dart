import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// One sans-serif type scale. Hierarchy comes from size, weight and
/// color — every numeric style carries tabular figures.
class AppTypography {
  AppTypography._();

  static const List<FontFeature> _tabular = [FontFeature.tabularFigures()];

  static const TextStyle heroBalance = TextStyle(
    fontSize: 38,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.8,
    height: 1.08,
    fontFeatures: _tabular,
  );

  static const TextStyle heroLabel = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 1.2,
  );

  static const TextStyle delta = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    fontFeatures: _tabular,
  );

  static const TextStyle sectionTitle = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.2,
  );

  static const TextStyle rowTitle = TextStyle(
    fontSize: 15.5,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.1,
  );

  static const TextStyle rowMeta = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w400,
  );

  static const TextStyle rowAmount = TextStyle(
    fontSize: 15.5,
    fontWeight: FontWeight.w600,
    fontFeatures: _tabular,
  );

  static const TextStyle cardTitle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.1,
  );

  static const TextStyle cardValue = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.4,
    fontFeatures: _tabular,
  );

  static const TextStyle cardCaption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    fontFeatures: _tabular,
  );

  static const TextStyle microLabel = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.8,
  );
}

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme =>
      _build(AppPalettes.light, Brightness.light);
  static ThemeData get darkTheme => _build(AppPalettes.dark, Brightness.dark);

  static ThemeData _build(AppPalette palette, Brightness brightness) {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: const Color(0xFF111111),
          brightness: brightness,
        ).copyWith(
          surface: palette.surface,
          onSurface: palette.ink,
          primary: palette.ctaBackground,
          onPrimary: palette.ctaForeground,
          error: palette.expense,
        );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: palette.canvas,
      extensions: [palette],
      appBarTheme: AppBarTheme(
        backgroundColor: palette.canvas,
        foregroundColor: palette.ink,
        elevation: 0,
        centerTitle: false,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.transparent,
        modalBackgroundColor: Colors.transparent,
        elevation: 0,
      ),
      dividerTheme: DividerThemeData(
        color: palette.hairline,
        thickness: 1,
        space: 1,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: palette.ink,
        selectionColor: palette.ink.withValues(alpha: 0.18),
        selectionHandleColor: palette.ink,
      ),
    );
  }
}

extension AppPaletteX on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalettes.light;
}
