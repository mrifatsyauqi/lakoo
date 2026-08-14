import '../../../core/error/app_error.dart';
import '../../../core/error/result.dart';
import '../../../core/logging/app_logger.dart';
import '../../../core/utils/slug.dart';
import '../../domains/application/domain_service.dart';
import '../../store/application/store_defaults_service.dart';
import '../../store/application/store_service.dart';
import '../../subscription/application/subscription_service.dart';
import '../../tenant/application/membership_service.dart';
import '../../tenant/application/tenant_service.dart';
import '../../theme/application/theme_service.dart';
import '../domain/entities/onboarding_result.dart';
import '../domain/entities/onboarding_summary.dart';
import '../domain/onboarding_repository.dart';

/// Orchestrates merchant onboarding end to end
/// (MERCHANT_ONBOARDING_LAAQO_v2.0.md, PROMPT_02 "MerchantOnboardingService"
/// requirement), coordinating [TenantService], [MembershipService],
/// [StoreService], [SubscriptionService], [ThemeService],
/// [StoreDefaultsService], and [DomainService].
///
/// The actual multi-table WRITE (tenant + membership + store + subscription
/// + theme + domain + default menu) is centralized in a single Postgres
/// `SECURITY DEFINER` RPC (`provision_merchant_onboarding`, reached through
/// [OnboardingRepository]) so it is genuinely atomic and can cross the RLS
/// "bootstrap" gap for a brand-new user with no membership yet. This
/// service's job is everything around that write: pre-flight availability
/// checks, short-circuiting already-onboarded users, and reading the
/// result back through each sub-service to confirm the full `TenantContext`
/// is queryable, not just written.
class MerchantOnboardingService {
  MerchantOnboardingService({
    required OnboardingRepository onboardingRepository,
    required TenantService tenantService,
    required MembershipService membershipService,
    required StoreService storeService,
    required SubscriptionService subscriptionService,
    required ThemeService themeService,
    required StoreDefaultsService storeDefaultsService,
    required DomainService domainService,
    required String platformDomain,
    required AppLogger logger,
  })  : _onboardingRepository = onboardingRepository,
        _tenantService = tenantService,
        _membershipService = membershipService,
        _storeService = storeService,
        _subscriptionService = subscriptionService,
        _themeService = themeService,
        _storeDefaultsService = storeDefaultsService,
        _domainService = domainService,
        _platformDomain = platformDomain,
        _logger = logger;

  final OnboardingRepository _onboardingRepository;
  final TenantService _tenantService;
  final MembershipService _membershipService;
  final StoreService _storeService;
  final SubscriptionService _subscriptionService;
  final ThemeService _themeService;
  final StoreDefaultsService _storeDefaultsService;
  final DomainService _domainService;
  final String _platformDomain;
  final AppLogger _logger;

  /// CheckUser step: whether the current user has already provisioned a
  /// tenant, so the onboarding flow (and the router) can skip straight to
  /// the dashboard instead of re-running "create store".
  Future<Result<bool>> hasCompletedOnboarding() async {
    final result = await _tenantService.currentTenant();
    return result.map((tenant) => tenant != null);
  }

  /// ChooseURL step: debounced by the caller (presentation layer), not
  /// here -- this is a single availability check.
  Future<Result<bool>> isSubdomainAvailable(String subdomain) {
    return _domainService.checkSubdomainAvailability(
      subdomain: slugify(subdomain),
      platformDomain: _platformDomain,
    );
  }

  /// Provisions the merchant's tenant/store atomically. [idempotencyKey]
  /// must be generated once per onboarding attempt by the caller (e.g. the
  /// onboarding controller) and reused across retries of the same attempt,
  /// so a flaky connection cannot create duplicate tenants
  /// (DATABASE_SCHEMA_LAAQO_v2.0.md SS52, `scope = merchant_onboarding`).
  Future<Result<OnboardingResult>> provisionStore({
    required String idempotencyKey,
    required String storeName,
    required String subdomain,
    String? themePresetSlug,
    String? planSlug,
  }) async {
    _logger.info('onboarding_started');

    final storeSlug = slugify(storeName);
    final subdomainSlug = slugify(subdomain);

    if (storeSlug.isEmpty) {
      return const Result.failure(ValidationError('Nama toko tidak valid.'));
    }
    if (subdomainSlug.isEmpty) {
      return const Result.failure(ValidationError('URL toko tidak valid.'));
    }

    final availability = await isSubdomainAvailable(subdomainSlug);
    if (availability.isFailure) {
      _logger.warn('subdomain_check_failed', error: availability.errorOrNull);
      return Result.failure(availability.errorOrNull!);
    }
    if (availability.valueOrNull != true) {
      _logger.info('subdomain_check_failed', data: {'reason': 'taken'});
      return const Result.failure(
          ConflictError('URL toko sudah digunakan. Pilih URL lain.'));
    }

    final result = await _onboardingRepository.provisionMerchant(
      idempotencyKey: idempotencyKey,
      storeName: storeName,
      storeSlug: storeSlug,
      subdomain: subdomainSlug,
      platformDomain: _platformDomain,
      themePresetSlug: themePresetSlug,
      planSlug: planSlug,
    );

    result.fold(
      (_) => _logger.info('provisioning_completed'),
      (error) => _logger.warn('provisioning_failed', error: error),
    );

    return result;
  }

  /// StoreReady step: reads the freshly-provisioned context back through
  /// every onboarding sub-service, for the confirmation screen.
  Future<Result<OnboardingSummary>> loadSummary() async {
    final tenantResult = await _tenantService.currentTenant();
    if (tenantResult.isFailure) {
      return Result.failure(tenantResult.errorOrNull!);
    }

    final membershipsResult = await _membershipService.currentMemberships();
    if (membershipsResult.isFailure) {
      return Result.failure(membershipsResult.errorOrNull!);
    }

    final storeResult = await _storeService.currentStore();
    if (storeResult.isFailure) {
      return Result.failure(storeResult.errorOrNull!);
    }

    final subscriptionResult = await _subscriptionService.currentSubscription();
    if (subscriptionResult.isFailure) {
      return Result.failure(subscriptionResult.errorOrNull!);
    }

    final themeResult = await _themeService.currentTheme();
    if (themeResult.isFailure) {
      return Result.failure(themeResult.errorOrNull!);
    }

    final menuResult = await _storeDefaultsService.currentMainMenu();
    if (menuResult.isFailure) {
      return Result.failure(menuResult.errorOrNull!);
    }

    return Result.success(OnboardingSummary(
      tenant: tenantResult.valueOrNull,
      memberships: membershipsResult.valueOrNull ?? const [],
      store: storeResult.valueOrNull,
      subscription: subscriptionResult.valueOrNull,
      theme: themeResult.valueOrNull,
      mainMenu: menuResult.valueOrNull,
    ));
  }
}
