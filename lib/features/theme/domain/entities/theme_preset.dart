import 'package:equatable/equatable.dart';

/// Platform-owned starting-point theme configuration, mirroring the
/// `theme_presets` table (DATABASE_SCHEMA_LAAQO_v2.0.md SS40). Referenced
/// by `slug` (e.g. `minimal`, `fashion`) -- never by a hardcoded id.
class ThemePreset extends Equatable {
  const ThemePreset({
    required this.id,
    required this.slug,
    required this.name,
    required this.defaultConfig,
  });

  final String id;
  final String slug;
  final String name;
  final Map<String, dynamic> defaultConfig;

  @override
  List<Object?> get props => [id, slug, name, defaultConfig];
}
