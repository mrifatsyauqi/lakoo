import '../../../core/error/result.dart';
import 'entities/membership.dart';
import 'entities/tenant.dart';

/// Post-authentication tenant context, per ARCHITECTURE_LAKOO_v2.0.md SS16
/// (`TenantContext`, distinct from the pre-auth [StoreContext]).
///
/// Presentation/application code depends only on this interface, never on
/// Supabase directly.
abstract interface class TenantRepository {
  /// The tenant the current authenticated user belongs to, or `null` if
  /// they have not completed onboarding yet.
  Future<Result<Tenant?>> currentTenant();

  /// The current user's memberships (MVP: at most one, per the
  /// `1 User = 1 Tenant = 1 Store` policy -- schema remains multi-tenant
  /// ready).
  Future<Result<List<Membership>>> currentMemberships();
}
