import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

import '../../../core/error/app_error.dart';
import '../../../core/error/result.dart';
import '../../../core/networking/supabase_error_mapper.dart';
import '../domain/entities/theme.dart';
import '../domain/entities/theme_preset.dart';
import '../domain/theme_repository.dart';

/// [ThemeRepository] backed by Supabase PostgREST. `theme_presets` is
/// platform-owned and readable by any authenticated user (needed for the
/// onboarding "choose theme" step); `themes` relies on the
/// `themes_select_member` RLS policy to scope rows to the caller's store.
class SupabaseThemeRepository implements ThemeRepository {
  SupabaseThemeRepository({supabase.SupabaseClient? client})
      : _client = client ?? supabase.Supabase.instance.client;

  final supabase.SupabaseClient _client;

  @override
  Future<Result<List<ThemePreset>>> listPresets() async {
    try {
      final rows = await _client
          .from('theme_presets')
          .select()
          .eq('status', 'active')
          .order('name');
      return Result.success(rows.map(_toThemePreset).toList(growable: false));
    } catch (e) {
      return Result.failure(mapSupabaseError(e));
    }
  }

  @override
  Future<Result<StoreTheme?>> currentTheme() async {
    if (_client.auth.currentUser == null) {
      return const Result.failure(AuthenticationError('Sesi tidak ditemukan.'));
    }
    try {
      final row = await _client.from('themes').select().limit(1).maybeSingle();
      return Result.success(row == null ? null : _toStoreTheme(row));
    } catch (e) {
      return Result.failure(mapSupabaseError(e));
    }
  }

  ThemePreset _toThemePreset(Map<String, dynamic> row) => ThemePreset(
        id: row['id'] as String,
        slug: row['slug'] as String,
        name: row['name'] as String,
        defaultConfig:
            (row['default_config_json'] as Map).cast<String, dynamic>(),
      );

  StoreTheme _toStoreTheme(Map<String, dynamic> row) => StoreTheme(
        id: row['id'] as String,
        storeId: row['store_id'] as String,
        presetId: row['preset_id'] as String,
        name: row['name'] as String,
        status: ThemeStatus.values.byName(row['status'] as String),
        currentVersionId: row['current_version_id'] as String?,
      );
}
