
import 'package:flutter/material.dart';
import 'package:nctu_app/core/constant/app_color.dart';

abstract final class AppTheme {
  static final ThemeData light = _build(
    Brightness.light,
    AppPalette.light,
  );

  static final ThemeData dark = _build(
    Brightness.dark,
    AppPalette.dark,
  );

  static ThemeData _build(Brightness brightness, AppPalette p) {
    final scheme = ColorScheme.fromSeed(
      seedColor: p.primaryGreen,
      brightness: brightness,
    ).copyWith(
      primary: p.primaryGreen,
      onPrimary: p.onPrimary,
      surface: p.surface,
      onSurface: p.primaryText,
      error: p.error,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: 'Poppins',
      fontFamilyFallback: const ['Cairo'],

      scaffoldBackgroundColor: p.screenBackground,
      canvasColor: p.surface,
      dividerColor: p.neutral,
      colorScheme: scheme,

      appBarTheme: AppBarTheme(
        backgroundColor: p.screenBackground,
        foregroundColor: p.primaryText,
        elevation: 0,
        centerTitle: true,
      ),

      cardTheme: CardThemeData(
        color: p.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.surface,
        hintStyle: TextStyle(color: p.secondaryText),
        labelStyle: TextStyle(color: p.secondaryText),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: p.neutral),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: p.neutral),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: p.primaryGreen, width: 1.5),
        ),
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: p.primaryGreen,
        contentTextStyle: TextStyle(color: p.onPrimary),
        behavior: SnackBarBehavior.floating,
      ),

      extensions: <ThemeExtension<dynamic>>[p],
    );
  }
}
