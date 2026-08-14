import 'package:equatable/equatable.dart';

/// Mutable working copy a merchant edits before publishing, mirroring the
/// `theme_drafts` table (DATABASE_SCHEMA_LAQOO_v2.0.md SS43). Editing a
/// draft never changes the live storefront -- full customizer editing is
/// out of Phase 2 scope; only the provisioned starter draft exists here.
class ThemeDraft extends Equatable {
  const ThemeDraft({
    required this.id,
    required this.themeId,
    required this.configJson,
  });

  final String id;
  final String themeId;
  final Map<String, dynamic> configJson;

  @override
  List<Object?> get props => [id, themeId, configJson];
}
