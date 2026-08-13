import 'package:flutter/painting.dart';

/// Semantic color tokens, per THEME_SYSTEM_LAKOO_v2.0.md SS7.
///
/// These are the Lakoo platform defaults (used for auth/dashboard chrome
/// and as the base a merchant's theme customizes). Components must reference
/// these semantic tokens, never hardcoded `Color(0x...)` literals
/// (DEVELOPMENT_RULES_LAKOO_v2.0.md SS13).
abstract final class LakooColors {
  static const primary = Color(0xFF1E5E4A);
  static const primaryDark = Color(0xFF123D30);
  static const secondary = Color(0xFFB8895A);
  static const accent = Color(0xFFE0A458);

  static const background = Color(0xFFFFFFFF);
  static const surface = Color(0xFFF6F5F2);

  static const textPrimary = Color(0xFF1A1A1A);
  static const textSecondary = Color(0xFF6B6B6B);
  static const border = Color(0xFFE2E0DB);

  static const success = Color(0xFF2E7D32);
  static const warning = Color(0xFFB26A00);
  static const error = Color(0xFFC62828);
}
