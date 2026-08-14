import 'package:equatable/equatable.dart';

/// Immutable, published theme snapshot, mirroring the `theme_versions`
/// table (DATABASE_SCHEMA_LAKOO_v2.0.md SS42). Never mutated after
/// creation -- rollback creates a new version instead.
class ThemeVersion extends Equatable {
  const ThemeVersion({
    required this.id,
    required this.themeId,
    required this.versionNumber,
    required this.configJson,
    this.publishedAt,
  });

  final String id;
  final String themeId;
  final int versionNumber;
  final Map<String, dynamic> configJson;
  final DateTime? publishedAt;

  @override
  List<Object?> get props =>
      [id, themeId, versionNumber, configJson, publishedAt];
}
