import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

import '../../../core/error/app_error.dart';
import '../../../core/error/result.dart';
import '../../../core/networking/supabase_error_mapper.dart';
import '../../store/domain/entities/store_context.dart';
import '../domain/domain_repository.dart';

/// [DomainRepository] backed by the `check_subdomain_availability` and
/// `resolve_store_by_host` Postgres RPC functions
/// (`supabase/migrations/20260814000001_phase2_tenant_store_foundation.sql`).
///
/// These implement the documented REST contracts
/// (API_SPEC_LAAQO_v2.0.md "Resolve Store by Host") as Supabase RPC calls
/// rather than a separate custom API server, consistent with Phase 1's
/// `SupabaseAuthRepository` precedent of talking to Supabase directly.
class SupabaseDomainRepository implements DomainRepository {
  SupabaseDomainRepository({supabase.SupabaseClient? client})
      : _client = client ?? supabase.Supabase.instance.client;

  final supabase.SupabaseClient _client;

  @override
  Future<Result<bool>> checkSubdomainAvailability({
    required String subdomain,
    required String platformDomain,
  }) async {
    try {
      final result =
          await _client.rpc<bool>('check_subdomain_availability', params: {
        'p_subdomain': subdomain,
        'p_platform_domain': platformDomain,
      });
      return Result.success(result);
    } catch (e) {
      return Result.failure(mapSupabaseError(e,
          fallbackMessage: 'Tidak dapat memeriksa ketersediaan URL.'));
    }
  }

  @override
  Future<Result<StoreContext>> resolveStoreByHost(String host) async {
    try {
      final result = await _client.rpc<Map<String, dynamic>?>(
          'resolve_store_by_host',
          params: {'p_host': host});
      if (result == null) {
        return const Result.failure(NotFoundError('Toko tidak ditemukan.'));
      }
      return Result.success(_toStoreContext(result));
    } catch (e) {
      return Result.failure(mapSupabaseError(e));
    }
  }

  StoreContext _toStoreContext(Map<String, dynamic> map) => StoreContext(
        storeId: map['store_id'] as String,
        storeName: map['store_name'] as String,
        domain: map['domain'] as String,
        subscriptionStatus: map['subscription_status'] as String? ?? 'unknown',
        themeVersionId: map['theme_version_id'] as String?,
        settings:
            (map['settings'] as Map?)?.cast<String, dynamic>() ?? const {},
        featureFlags:
            (map['feature_flags'] as Map?)?.cast<String, dynamic>() ?? const {},
      );
}
