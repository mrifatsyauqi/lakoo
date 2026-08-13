import 'package:flutter/material.dart';

import 'tokens/color_tokens.dart';
import 'tokens/radius_tokens.dart';
import 'tokens/typography_tokens.dart';

/// Composes design tokens into a Flutter [ThemeData].
///
/// This is the Lakoo platform default theme (auth, dashboard chrome, and the
/// storefront fallback before a merchant's published theme is available --
/// THEME_SYSTEM_LAKOO_v2.0.md SS47). Merchant theme customization maps into
/// these same tokens rather than bypassing them (SS51).
abstract final class LakooTheme {
  static ThemeData light() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: LakooColors.primary,
      primary: LakooColors.primary,
      secondary: LakooColors.secondary,
      error: LakooColors.error,
      surface: LakooColors.surface,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: LakooColors.background,
      fontFamily: LakooTypography.fontFamily,
      textTheme: const TextTheme(
        headlineLarge: LakooTypography.heading1,
        headlineMedium: LakooTypography.heading2,
        headlineSmall: LakooTypography.heading3,
        bodyLarge: LakooTypography.body,
        bodyMedium: LakooTypography.bodySecondary,
        labelLarge: LakooTypography.button,
        bodySmall: LakooTypography.caption,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: LakooColors.background,
        foregroundColor: LakooColors.textPrimary,
        elevation: 0,
        centerTitle: false,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: LakooColors.primary,
          foregroundColor: Colors.white,
          textStyle: LakooTypography.button,
          minimumSize: const Size.fromHeight(48),
          shape: const RoundedRectangleBorder(borderRadius: LakooRadius.mdAll),
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: LakooColors.surface,
        border: OutlineInputBorder(
          borderRadius: LakooRadius.mdAll,
          borderSide: BorderSide(color: LakooColors.border),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      cardTheme: const CardTheme(
        color: LakooColors.background,
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: LakooRadius.mdAll),
      ),
    );
  }
}
