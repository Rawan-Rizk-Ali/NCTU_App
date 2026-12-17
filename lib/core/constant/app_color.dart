import 'package:flutter/material.dart';

/// الألوان الأصلية. هي مصدر الفاتح، وبتفضل موجودة لحد ما كل الشاشات تتحوّل.
class AppColors {
  AppColors._();

  // Brand
  static const Color primaryGreen = Color(0xFF274438);
  static const Color screenBackground =
      Color.from(alpha: 1, red: 0.902, green: 0.859, blue: 0.796);
  static const Color surface = Color(0xFFFBF2E9);

  // Additional UI Colors
  static const Color iconBackground = Color(0xFFE5E7D9);
  static const Color cardIconBackground = Color(0xFFEAE5D9);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color transparent = Colors.transparent;

  // Text
  static const Color primaryText = Color(0xFF1B1A17);
  static const Color secondaryText = Color(0xFF6A6960);

  // Status colors
  static const Color success = Color(0xFF64A992);
  static const Color error = Color(0xFFB55A52);
  static const Color neutral = Color(0xFFC8C3BD);
  static const Color danger = Color(0xFFB04C4C);
}

/// الألوان اللي بتتغيّر مع الثيم (فاتح / دارك)
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  // Brand
  final Color primaryGreen;
  final Color screenBackground;
  final Color surface;

  // Additional UI Colors
  final Color iconBackground;
  final Color cardIconBackground;
  final Color onPrimary;

  // Text
  final Color primaryText;
  final Color secondaryText;

  // Status colors
  final Color success;
  final Color error;
  final Color neutral;
  final Color danger;

  const AppPalette({
    required this.primaryGreen,
    required this.screenBackground,
    required this.surface,
    required this.iconBackground,
    required this.cardIconBackground,
    required this.onPrimary,
    required this.primaryText,
    required this.secondaryText,
    required this.success,
    required this.error,
    required this.neutral,
    required this.danger,
  });

  /// ثابت في الثيمين، وموجود هنا عشان `context.colors.transparent` تشتغل
  Color get transparent => Colors.transparent;

  /// الفاتح: نفس ألوانك الحالية
  static const AppPalette light = AppPalette(
    primaryGreen: AppColors.primaryGreen,
    screenBackground: AppColors.screenBackground,
    surface: AppColors.surface,
    iconBackground: AppColors.iconBackground,
    cardIconBackground: AppColors.cardIconBackground,
    onPrimary: AppColors.onPrimary,
    primaryText: AppColors.primaryText,
    secondaryText: AppColors.secondaryText,
    success: AppColors.success,
    error: AppColors.error,
    neutral: AppColors.neutral,
    danger: AppColors.danger,
  );

 /// Dark Mode: Warm Classic Theme
static const AppPalette dark = AppPalette(
  // Brand
  primaryGreen: Color(0xFF355647),
  screenBackground: Color(0xFF191F1A),
  surface: Color(0xFF252D26),

  // Additional UI Colors
  iconBackground: Color(0xFF343D32),
  cardIconBackground: Color(0xFF30382F),
  onPrimary: Color(0xFFF5F0E6),

  // Text
  primaryText: Color(0xFFF0E9DC),
  secondaryText: Color(0xFFB5B3A7),

  // Status colors
  success: Color(0xFF8EAE96),
  error: Color(0xFFD18A80),
  neutral: Color(0xFF485047),
  danger: Color(0xFFD58B83),
);
  @override
  AppPalette copyWith({
    Color? primaryGreen,
    Color? screenBackground,
    Color? surface,
    Color? iconBackground,
    Color? cardIconBackground,
    Color? onPrimary,
    Color? primaryText,
    Color? secondaryText,
    Color? success,
    Color? error,
    Color? neutral,
    Color? danger,
  }) {
    return AppPalette(
      primaryGreen: primaryGreen ?? this.primaryGreen,
      screenBackground: screenBackground ?? this.screenBackground,
      surface: surface ?? this.surface,
      iconBackground: iconBackground ?? this.iconBackground,
      cardIconBackground: cardIconBackground ?? this.cardIconBackground,
      onPrimary: onPrimary ?? this.onPrimary,
      primaryText: primaryText ?? this.primaryText,
      secondaryText: secondaryText ?? this.secondaryText,
      success: success ?? this.success,
      error: error ?? this.error,
      neutral: neutral ?? this.neutral,
      danger: danger ?? this.danger,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      primaryGreen: Color.lerp(primaryGreen, other.primaryGreen, t)!,
      screenBackground:
          Color.lerp(screenBackground, other.screenBackground, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      iconBackground: Color.lerp(iconBackground, other.iconBackground, t)!,
      cardIconBackground:
          Color.lerp(cardIconBackground, other.cardIconBackground, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      primaryText: Color.lerp(primaryText, other.primaryText, t)!,
      secondaryText: Color.lerp(secondaryText, other.secondaryText, t)!,
      success: Color.lerp(success, other.success, t)!,
      error: Color.lerp(error, other.error, t)!,
      neutral: Color.lerp(neutral, other.neutral, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
    );
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get colors => Theme.of(this).extension<AppPalette>()!;
}