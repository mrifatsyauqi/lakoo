import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

import '../../../core/error/app_error.dart';
import '../../../core/error/result.dart';
import '../../../core/networking/supabase_error_mapper.dart';
import '../domain/entities/membership.dart';
import '../domain/entities/tenant.dart';
import '../domain/tenant_repository.dart';

/// [TenantRepository] backed by Supabase PostgREST.
///
/// Relies on RLS (DATABASE_SCHEMA_LAKOO_v2.0.md SS53-54) as the source of
/// tenant-scoping truth: queries are unfiltered by `tenant_id` because the
/// `tenants_select_member` policy already restricts rows to the caller's
/// own tenant. A client-supplied `tenant_id` filter would be redundant, not
/// authoritative -- authorization is enforced by the database, not by this
/// query shape.
class SupabaseTenantRepository implements TenantRepository {
  SupabaseTenantRepository({supabase.SupabaseClient? client})
      : _client = client ?? supabase.Supabase.instance.client;

  final supabase.SupabaseClient _client;

  @override
  Future<Result<Tenant?>> currentTenant() async {
    if (_client.auth.currentUser == null) {
      return const Result.failure(AuthenticationError('Sesi tidak ditemukan.'));
    }
    try {
      final row = await _client.from('tenants').select().limit(1).maybeSingle();
      return Result.success(row == null ? null : _toTenant(row));
    } catch (e) {
      return Result.failure(mapSupabaseError(e));
    }
  }

  @override
  Future<Result<List<Membership>>> currentMemberships() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      return const Result.failure(AuthenticationError('Sesi tidak ditemukan.'));
    }
    try {
      final rows =
          await _client.from('memberships').select().eq('user_id', userId);
      return Result.success(rows.map(_toMembership).toList(growable: false));
    } catch (e) {
      return Result.failure(mapSupabaseError(e));
    }
  }

  Tenant _toTenant(Map<String, dynamic> row) => Tenant(
        id: row['id'] as String,
        name: row['name'] as String,
        slug: row['slug'] as String,
        status: TenantStatus.values.byName(row['status'] as String),
      );

  Membership _toMembership(Map<String, dynamic> row) => Membership(
        id: row['id'] as String,
        tenantId: row['tenant_id'] as String,
        userId: row['user_id'] as String,
        role: MembershipRole.values.byName(row['role'] as String),
        status: MembershipStatus.values.byName(row['status'] as String),
      );
}
