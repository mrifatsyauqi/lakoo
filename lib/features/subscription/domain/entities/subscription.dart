import 'package:equatable/equatable.dart';

/// A tenant's subscription to a [Plan], mirroring the `subscriptions`
/// table (DATABASE_SCHEMA_LAAQO_v2.0.md SS48). Quota/usage is enforced at
/// `tenant_id`, never `store_id` (SS49).
class Subscription extends Equatable {
  const Subscription({
    required this.id,
    required this.tenantId,
    required this.planId,
    required this.status,
    this.trialEndsAt,
    this.renewsAt,
  });

  final String id;
  final String tenantId;
  final String planId;
  final SubscriptionStatus status;
  final DateTime? trialEndsAt;
  final DateTime? renewsAt;

  @override
  List<Object?> get props =>
      [id, tenantId, planId, status, trialEndsAt, renewsAt];
}

enum SubscriptionStatus {
  trial,
  active,
  pastDue,
  gracePeriod,
  cancelled,
  suspended,
  expired,
}
