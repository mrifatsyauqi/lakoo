import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

import '../../../core/error/app_error.dart';
import '../../../core/error/result.dart';
import '../../../core/networking/supabase_error_mapper.dart';
import '../domain/entities/plan.dart';
import '../domain/entities/subscription.dart';
import '../domain/subscription_repository.dart';

/// [SubscriptionRepository] backed by Supabase PostgREST. Relies on the
/// `subscriptions_select_member` RLS policy to scope rows to the caller's
/// tenant; `plans` is platform-owned and readable by any authenticated user.
class SupabaseSubscriptionRepository implements SubscriptionRepository {
  SupabaseSubscriptionRepository({supabase.SupabaseClient? client})
      : _client = client ?? supabase.Supabase.instance.client;

  final supabase.SupabaseClient _client;

  @override
  Future<Result<Subscription?>> currentSubscription() async {
    if (_client.auth.currentUser == null) {
      return const Result.failure(AuthenticationError('Sesi tidak ditemukan.'));
    }
    try {
      final row =
          await _client.from('subscriptions').select().limit(1).maybeSingle();
      return Result.success(row == null ? null : _toSubscription(row));
    } catch (e) {
      return Result.failure(mapSupabaseError(e));
    }
  }

  @override
  Future<Result<List<Plan>>> listPlans() async {
    try {
      final rows = await _client
          .from('plans')
          .select()
          .eq('status', 'active')
          .order('price_monthly');
      return Result.success(rows.map(_toPlan).toList(growable: false));
    } catch (e) {
      return Result.failure(mapSupabaseError(e));
    }
  }

  Plan _toPlan(Map<String, dynamic> row) => Plan(
        id: row['id'] as String,
        name: row['name'] as String,
        slug: row['slug'] as String,
        priceMonthly: (row['price_monthly'] as num).toDouble(),
        priceYearly: (row['price_yearly'] as num).toDouble(),
        currency: row['currency'] as String,
      );

  Subscription _toSubscription(Map<String, dynamic> row) => Subscription(
        id: row['id'] as String,
        tenantId: row['tenant_id'] as String,
        planId: row['plan_id'] as String,
        status: _toSubscriptionStatus(row['status'] as String),
        trialEndsAt: _parseDate(row['trial_ends_at']),
        renewsAt: _parseDate(row['renews_at']),
      );

  DateTime? _parseDate(Object? value) =>
      value == null ? null : DateTime.parse(value as String);

  SubscriptionStatus _toSubscriptionStatus(String value) => switch (value) {
        'trial' => SubscriptionStatus.trial,
        'active' => SubscriptionStatus.active,
        'past_due' => SubscriptionStatus.pastDue,
        'grace_period' => SubscriptionStatus.gracePeriod,
        'cancelled' => SubscriptionStatus.cancelled,
        'suspended' => SubscriptionStatus.suspended,
        'expired' => SubscriptionStatus.expired,
        _ => throw ArgumentError('Unknown subscription status: $value'),
      };
}
