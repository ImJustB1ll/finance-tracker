import 'package:material_ui/material_ui.dart';

/// Fixed artwork and semantic color tokens.
class AppColors {
  AppColors._();

  // ── Semantic finance colors ──────────────────────────────────
  static const Color incomeLight = Color(0xFF28A745);
  static const Color incomeDark = Color(0xFF34C759);
  static const Color expense = Color(0xFFFF3B30);
  static const Color warning = Color(0xFFFF9500);

  // ── Hero bento artwork gradient presets ──────────────────────
  // Deep teal / indigo / cyan aurora — Monthly Cash Flow card.
  static const LinearGradient cashFlowAuroraGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF0B4F6C),
      Color(0xFF1F3A93),
      Color(0xFF3D2E8C),
      Color(0xFF157F9C),
      Color(0xFF22B8CF),
    ],
    stops: [0.0, 0.28, 0.55, 0.78, 1.0],
  );

  // Deep indigo / violet / teal — Analytics net-flow hero.
  static const LinearGradient analyticsHeroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF141B3C),
      Color(0xFF2E2A72),
      Color(0xFF5B3FA8),
      Color(0xFF2F6690),
      Color(0xFF37A3C4),
    ],
    stops: [0.0, 0.26, 0.54, 0.80, 1.0],
  );

  // Warm sunset coral / amber — Savings Goals card.
  static const LinearGradient savingsWarmGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFFF8A5B),
      Color(0xFFFFB84D),
      Color(0xFFF2545B),
      Color(0xFFE8506E),
    ],
    stops: [0.0, 0.4, 0.72, 1.0],
  );

  // Deep matte charcoal-slate — Debts & Upcoming card.
  static const LinearGradient darkSlateCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF2A2F3A), Color(0xFF22262F), Color(0xFF181B22)],
    stops: [0.0, 0.55, 1.0],
  );

  // ── Category chart palette (avoids green/red so it never
  //    collides with income/expense semantics) ────────────────────
  static const Color catIndigo = Color(0xFF5B6CFF);
  static const Color catPurple = Color(0xFF9E77ED);
  static const Color catTeal = Color(0xFF2ED3B7);
  static const Color catAmber = Color(0xFFFDB022);
  static const Color catPink = Color(0xFFF670C7);
  static const Color catGray = Color(0xFF98A2B3);
}

/// Mode-aware surface / ink / hairline palette exposed through
/// [ThemeData.extensions] so every widget adapts to light and dark.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.canvas,
    required this.surface,
    required this.ink,
    required this.inkMuted,
    required this.inkSubtle,
    required this.hairline,
    required this.border,
    required this.income,
    required this.expense,
    required this.warning,
    required this.ctaBackground,
    required this.ctaForeground,
    required this.sheetBackground,
    required this.inputBackground,
  });

  final Color canvas;
  final Color surface;
  final Color ink;
  final Color inkMuted;
  final Color inkSubtle;
  final Color hairline;
  final Color border;
  final Color income;
  final Color expense;
  final Color warning;
  final Color ctaBackground;
  final Color ctaForeground;
  final Color sheetBackground;
  final Color inputBackground;

  @override
  AppPalette copyWith({
    Color? canvas,
    Color? surface,
    Color? ink,
    Color? inkMuted,
    Color? inkSubtle,
    Color? hairline,
    Color? border,
    Color? income,
    Color? expense,
    Color? warning,
    Color? ctaBackground,
    Color? ctaForeground,
    Color? sheetBackground,
    Color? inputBackground,
  }) {
    return AppPalette(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      ink: ink ?? this.ink,
      inkMuted: inkMuted ?? this.inkMuted,
      inkSubtle: inkSubtle ?? this.inkSubtle,
      hairline: hairline ?? this.hairline,
      border: border ?? this.border,
      income: income ?? this.income,
      expense: expense ?? this.expense,
      warning: warning ?? this.warning,
      ctaBackground: ctaBackground ?? this.ctaBackground,
      ctaForeground: ctaForeground ?? this.ctaForeground,
      sheetBackground: sheetBackground ?? this.sheetBackground,
      inputBackground: inputBackground ?? this.inputBackground,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      inkSubtle: Color.lerp(inkSubtle, other.inkSubtle, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      border: Color.lerp(border, other.border, t)!,
      income: Color.lerp(income, other.income, t)!,
      expense: Color.lerp(expense, other.expense, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      ctaBackground: Color.lerp(ctaBackground, other.ctaBackground, t)!,
      ctaForeground: Color.lerp(ctaForeground, other.ctaForeground, t)!,
      sheetBackground: Color.lerp(sheetBackground, other.sheetBackground, t)!,
      inputBackground: Color.lerp(inputBackground, other.inputBackground, t)!,
    );
  }
}

class AppPalettes {
  AppPalettes._();

  static const AppPalette light = AppPalette(
    canvas: Color(0xFFF8F8FA),
    surface: Color(0xFFFFFFFF),
    ink: Color(0xFF111111),
    inkMuted: Color(0xFF8E8E93),
    inkSubtle: Color(0xFFAEAEB2),
    hairline: Color(0xFFECECF0),
    border: Color(0xFFE5E5EA),
    income: AppColors.incomeLight,
    expense: AppColors.expense,
    warning: AppColors.warning,
    ctaBackground: Color(0xFF111111),
    ctaForeground: Color(0xFFFFFFFF),
    sheetBackground: Color(0xFFFFFFFF),
    inputBackground: Color(0xFFFFFFFF),
  );

  static const AppPalette dark = AppPalette(
    canvas: Color(0xFF000000),
    surface: Color(0xFF1C1C1E),
    ink: Color(0xFFFFFFFF),
    inkMuted: Color(0xFF8E8E93),
    inkSubtle: Color(0xFF636366),
    hairline: Color(0xFF1C1C1E),
    border: Color(0xFF2C2C2E),
    income: AppColors.incomeDark,
    expense: AppColors.expense,
    warning: AppColors.warning,
    ctaBackground: Color(0xFFFFFFFF),
    ctaForeground: Color(0xFF000000),
    sheetBackground: Color(0xFF1C1C1E),
    inputBackground: Color(0xFF1C1C1E),
  );
}