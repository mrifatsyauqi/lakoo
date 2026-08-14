import '../../../core/error/result.dart';
import '../domain/entities/membership.dart';
import '../domain/tenant_repository.dart';

/// `MembershipService` -- read-oriented application-layer facade over
/// membership data, used to confirm the caller's role (owner) after
/// onboarding and by the future "team members" dashboard screen.
class MembershipService {
  MembershipService(this._repository);

  final TenantRepository _repository;

  Future<Result<List<Membership>>> currentMemberships() =>
      _repository.currentMemberships();
}
