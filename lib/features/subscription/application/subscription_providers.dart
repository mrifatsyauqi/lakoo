import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/supabase_subscription_repository.dart';
import '../domain/subscription_repository.dart';
import 'subscription_service.dart';

final subscriptionRepositoryProvider = Provider<SubscriptionRepository>((ref) {
  return SupabaseSubscriptionRepository();
});

final subscriptionServiceProvider = Provider<SubscriptionService>((ref) {
  return SubscriptionService(ref.watch(subscriptionRepositoryProvider));
});
