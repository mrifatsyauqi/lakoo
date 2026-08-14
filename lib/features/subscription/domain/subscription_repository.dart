import '../../../core/error/result.dart';
import 'entities/plan.dart';
import 'entities/subscription.dart';

/// Backs `SubscriptionService`. Phase 2 scope is subscription-foundation
/// only (read access + the plan chosen at onboarding) -- billing UI and
/// plan changes are out of scope until a later phase.
abstract interface class SubscriptionRepository {
  Future<Result<Subscription?>> currentSubscription();

  Future<Result<List<Plan>>> listPlans();
}
