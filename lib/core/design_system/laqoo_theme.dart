import 'package:flutter/material.dart';

import 'tokens/color_tokens.dart';
import 'tokens/radius_tokens.dart';
import 'tokens/typography_tokens.dart';

/// Composes design tokens into a Flutter [ThemeData].
///
/// This is the Laqoo platform default theme (auth, dashboard chrome, and the
/// storefront fallback before a merchant's published theme is available --
/// THEME_SYSTEM_LAQOO_v2.0.md SS47). Merchant theme customization maps into
/// these same tokens rather than bypassing them (SS51).
abstract final class LaqooTheme {
  static ThemeData light() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: LaqooColors.primary,
      primary: LaqooColors.primary,
      secondary: LaqooColors.secondary,
      error: LaqooColors.error,
      surface: LaqooColors.surface,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: LaqooColors.background,
      fontFamily: LaqooTypography.fontFamily,
      textTheme: const TextTheme(
        headlineLarge: LaqooTypography.heading1,
        headlineMedium: LaqooTypography.heading2,
        headlineSmall: LaqooTypography.heading3,
        bodyLarge: LaqooTypography.body,
        bodyMedium: LaqooTypography.bodySecondary,
        labelLarge: LaqooTypography.button,
        bodySmall: LaqooTypography.caption,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: LaqooColors.background,
        foregroundColor: LaqooColors.textPrimary,
        elevation: 0,
        centerTitle: false,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: LaqooColors.primary,
          foregroundColor: Colors.white,
          textStyle: LaqooTypography.button,
          minimumSize: const Size.fromHeight(48),
          shape: const RoundedRectangleBorder(borderRadius: LaqooRadius.mdAll),
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: LaqooColors.surface,
        border: OutlineInputBorder(
          borderRadius: LaqooRadius.mdAll,
          borderSide: BorderSide(color: LaqooColors.border),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      cardTheme: const CardTheme(
        color: LaqooColors.background,
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: LaqooRadius.mdAll),
      ),
    );
  }
}
