import 'package:flutter/material.dart';

import 'tokens/color_tokens.dart';
import 'tokens/radius_tokens.dart';
import 'tokens/typography_tokens.dart';

/// Composes design tokens into a Flutter [ThemeData].
///
/// This is the Laaqo platform default theme (auth, dashboard chrome, and the
/// storefront fallback before a merchant's published theme is available --
/// THEME_SYSTEM_LAAQO_v2.0.md SS47). Merchant theme customization maps into
/// these same tokens rather than bypassing them (SS51).
abstract final class LaaqoTheme {
  static ThemeData light() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: LaaqoColors.primary,
      primary: LaaqoColors.primary,
      secondary: LaaqoColors.secondary,
      error: LaaqoColors.error,
      surface: LaaqoColors.surface,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: LaaqoColors.background,
      fontFamily: LaaqoTypography.fontFamily,
      textTheme: const TextTheme(
        headlineLarge: LaaqoTypography.heading1,
        headlineMedium: LaaqoTypography.heading2,
        headlineSmall: LaaqoTypography.heading3,
        bodyLarge: LaaqoTypography.body,
        bodyMedium: LaaqoTypography.bodySecondary,
        labelLarge: LaaqoTypography.button,
        bodySmall: LaaqoTypography.caption,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: LaaqoColors.background,
        foregroundColor: LaaqoColors.textPrimary,
        elevation: 0,
        centerTitle: false,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: LaaqoColors.primary,
          foregroundColor: Colors.white,
          textStyle: LaaqoTypography.button,
          minimumSize: const Size.fromHeight(48),
          shape: const RoundedRectangleBorder(borderRadius: LaaqoRadius.mdAll),
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: LaaqoColors.surface,
        border: OutlineInputBorder(
          borderRadius: LaaqoRadius.mdAll,
          borderSide: BorderSide(color: LaaqoColors.border),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      cardTheme: const CardThemeData(
        color: LaaqoColors.background,
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: LaaqoRadius.mdAll),
      ),
    );
  }
}
