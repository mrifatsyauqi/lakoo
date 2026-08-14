import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

import '../../../core/error/app_error.dart';
import '../../../core/error/result.dart';
import '../../../core/networking/supabase_error_mapper.dart';
import '../domain/entities/store.dart';
import '../domain/store_repository.dart';

/// [StoreRepository] backed by Supabase PostgREST. Relies on the
/// `stores_select_member` RLS policy to scope rows to the caller's tenant
/// (DATABASE_SCHEMA_LAAQO_v2.0.md SS53-54) -- see
/// `SupabaseTenantRepository` doc comment for the same rationale.
class SupabaseStoreRepository implements StoreRepository {
  SupabaseStoreRepository({supabase.SupabaseClient? client})
      : _client = client ?? supabase.Supabase.instance.client;

  final supabase.SupabaseClient _client;

  @override
  Future<Result<Store?>> currentStore() async {
    if (_client.auth.currentUser == null) {
      return const Result.failure(AuthenticationError('Sesi tidak ditemukan.'));
    }
    try {
      final row = await _client.from('stores').select().limit(1).maybeSingle();
      return Result.success(row == null ? null : _toStore(row));
    } catch (e) {
      return Result.failure(mapSupabaseError(e));
    }
  }

  Store _toStore(Map<String, dynamic> row) => Store(
        id: row['id'] as String,
        tenantId: row['tenant_id'] as String,
        name: row['name'] as String,
        slug: row['slug'] as String,
        currency: row['currency'] as String,
        timezone: row['timezone'] as String,
        status: StoreStatus.values.byName(row['status'] as String),
        description: row['description'] as String?,
        logoUrl: row['logo_url'] as String?,
        whatsappNumber: row['whatsapp_number'] as String?,
      );
}
