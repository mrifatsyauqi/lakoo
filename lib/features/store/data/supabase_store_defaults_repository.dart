import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

import '../../../core/error/app_error.dart';
import '../../../core/error/result.dart';
import '../../../core/networking/supabase_error_mapper.dart';
import '../domain/entities/menu.dart';
import '../domain/store_defaults_repository.dart';

/// [StoreDefaultsRepository] backed by Supabase PostgREST. Relies on the
/// `menus_select_member`/`menu_items_select_member` RLS policies to scope
/// rows to the caller's store.
class SupabaseStoreDefaultsRepository implements StoreDefaultsRepository {
  SupabaseStoreDefaultsRepository({supabase.SupabaseClient? client})
      : _client = client ?? supabase.Supabase.instance.client;

  final supabase.SupabaseClient _client;

  @override
  Future<Result<Menu?>> currentMainMenu() async {
    if (_client.auth.currentUser == null) {
      return const Result.failure(AuthenticationError('Sesi tidak ditemukan.'));
    }
    try {
      final row = await _client
          .from('menus')
          .select('*, menu_items(*)')
          .eq('location', 'main')
          .limit(1)
          .maybeSingle();
      return Result.success(row == null ? null : _toMenu(row));
    } catch (e) {
      return Result.failure(mapSupabaseError(e));
    }
  }

  Menu _toMenu(Map<String, dynamic> row) {
    final itemRows =
        (row['menu_items'] as List? ?? const []).cast<Map<String, dynamic>>();
    final items = itemRows.map(_toMenuItem).toList(growable: false)
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return Menu(
      id: row['id'] as String,
      storeId: row['store_id'] as String,
      name: row['name'] as String,
      location: row['location'] as String,
      items: items,
    );
  }

  MenuItem _toMenuItem(Map<String, dynamic> row) => MenuItem(
        id: row['id'] as String,
        menuId: row['menu_id'] as String,
        label: row['label'] as String,
        sortOrder: row['sort_order'] as int,
        url: row['url'] as String?,
      );
}
