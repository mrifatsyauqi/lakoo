import '../../../core/error/result.dart';
import '../domain/entities/plan.dart';
import '../domain/entities/subscription.dart';
import '../domain/subscription_repository.dart';

/// `SubscriptionService` -- read-oriented application-layer facade over
/// [SubscriptionRepository]. Phase 2 is subscription-foundation only:
/// reading the trial subscription created during onboarding and listing
/// plan choices -- billing/plan-change UI is out of scope.
class SubscriptionService {
  SubscriptionService(this._repository);

  final SubscriptionRepository _repository;

  Future<Result<Subscription?>> currentSubscription() =>
      _repository.currentSubscription();

  Future<Result<List<Plan>>> listPlans() => _repository.listPlans();
}
