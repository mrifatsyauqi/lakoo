import '../../../core/error/result.dart';
import '../domain/entities/tenant.dart';
import '../domain/tenant_repository.dart';

/// `TenantService` -- read-oriented application-layer facade over
/// [TenantRepository], used both during onboarding (CheckUser step: has
/// this user already provisioned a tenant?) and post-onboarding by the
/// authenticated dashboard (`TenantContext`).
class TenantService {
  TenantService(this._repository);

  final TenantRepository _repository;

  Future<Result<Tenant?>> currentTenant() => _repository.currentTenant();
}
