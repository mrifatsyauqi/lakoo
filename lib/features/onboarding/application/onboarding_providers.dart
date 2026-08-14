import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/configuration/app_config_provider.dart';
import '../../../core/logging/logger_provider.dart';
import '../../auth/application/auth_providers.dart';
import '../../domains/application/domain_providers.dart';
import '../../store/application/store_providers.dart';
import '../../subscription/application/subscription_providers.dart';
import '../../tenant/application/tenant_providers.dart';
import '../../theme/application/theme_providers.dart';
import '../../../core/error/result.dart';
import '../data/supabase_onboarding_repository.dart';
import '../domain/entities/onboarding_summary.dart';
import '../domain/onboarding_repository.dart';
import 'merchant_onboarding_service.dart';

final onboardingRepositoryProvider = Provider<OnboardingRepository>((ref) {
  return SupabaseOnboardingRepository();
});

final merchantOnboardingServiceProvider =
    Provider<MerchantOnboardingService>((ref) {
  final config = ref.watch(appConfigProvider);
  return MerchantOnboardingService(
    onboardingRepository: ref.watch(onboardingRepositoryProvider),
    tenantService: ref.watch(tenantServiceProvider),
    membershipService: ref.watch(membershipServiceProvider),
    storeService: ref.watch(storeServiceProvider),
    subscriptionService: ref.watch(subscriptionServiceProvider),
    themeService: ref.watch(themeServiceProvider),
    storeDefaultsService: ref.watch(storeDefaultsServiceProvider),
    domainService: ref.watch(domainServiceProvider),
    platformDomain: config.platformStoreDomain,
    logger: ref.watch(appLoggerProvider),
  );
});

/// CheckUser step + router guard input: whether the current authenticated
/// user has already provisioned a tenant/store. `false` (not `null`) when
/// signed out, so router redirect logic never has to special-case a third
/// state beyond loading/true/false.
final onboardingStatusProvider = FutureProvider<bool>((ref) async {
  final user = ref.watch(authStateProvider).valueOrNull;
  if (user == null) return false;

  final service = ref.watch(merchantOnboardingServiceProvider);
  final result = await service.hasCompletedOnboarding();
  return result.valueOrNull ?? false;
});

/// Store Ready step: reads the freshly-provisioned context back for the
/// confirmation screen.
final onboardingSummaryProvider =
    FutureProvider.autoDispose<Result<OnboardingSummary>>((ref) {
  final service = ref.watch(merchantOnboardingServiceProvider);
  return service.loadSummary();
});
