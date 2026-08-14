import 'package:flutter_test/flutter_test.dart';
import 'package:laaqo/core/error/app_error.dart';
import 'package:laaqo/core/error/result.dart';
import 'package:laaqo/core/logging/app_logger.dart';
import 'package:laaqo/features/domains/application/domain_service.dart';
import 'package:laaqo/features/onboarding/application/merchant_onboarding_service.dart';
import 'package:laaqo/features/onboarding/domain/entities/onboarding_result.dart';
import 'package:laaqo/features/onboarding/domain/onboarding_repository.dart';
import 'package:laaqo/features/store/application/store_defaults_service.dart';
import 'package:laaqo/features/store/application/store_service.dart';
import 'package:laaqo/features/store/domain/entities/store.dart';
import 'package:laaqo/features/subscription/application/subscription_service.dart';
import 'package:laaqo/features/tenant/application/membership_service.dart';
import 'package:laaqo/features/tenant/application/tenant_service.dart';
import 'package:laaqo/features/tenant/domain/entities/tenant.dart';
import 'package:laaqo/features/theme/application/theme_service.dart';
import 'package:mocktail/mocktail.dart';

class _MockOnboardingRepository extends Mock implements OnboardingRepository {}

class _MockTenantService extends Mock implements TenantService {}

class _MockMembershipService extends Mock implements MembershipService {}

class _MockStoreService extends Mock implements StoreService {}

class _MockSubscriptionService extends Mock implements SubscriptionService {}

class _MockThemeService extends Mock implements ThemeService {}

class _MockStoreDefaultsService extends Mock implements StoreDefaultsService {}

class _MockDomainService extends Mock implements DomainService {}

void main() {
  late _MockOnboardingRepository onboardingRepository;
  late _MockTenantService tenantService;
  late _MockMembershipService membershipService;
  late _MockStoreService storeService;
  late _MockSubscriptionService subscriptionService;
  late _MockThemeService themeService;
  late _MockStoreDefaultsService storeDefaultsService;
  late _MockDomainService domainService;
  late MerchantOnboardingService service;

  const platformDomain = 'laaqo.com';

  setUp(() {
    onboardingRepository = _MockOnboardingRepository();
    tenantService = _MockTenantService();
    membershipService = _MockMembershipService();
    storeService = _MockStoreService();
    subscriptionService = _MockSubscriptionService();
    themeService = _MockThemeService();
    storeDefaultsService = _MockStoreDefaultsService();
    domainService = _MockDomainService();

    service = MerchantOnboardingService(
      onboardingRepository: onboardingRepository,
      tenantService: tenantService,
      membershipService: membershipService,
      storeService: storeService,
      subscriptionService: subscriptionService,
      themeService: themeService,
      storeDefaultsService: storeDefaultsService,
      domainService: domainService,
      platformDomain: platformDomain,
      logger: AppLogger(),
    );
  });

  group('hasCompletedOnboarding', () {
    test('should be false when the user has no tenant yet', () async {
      when(() => tenantService.currentTenant())
          .thenAnswer((_) async => const Result.success(null));

      final result = await service.hasCompletedOnboarding();

      expect(result.valueOrNull, isFalse);
    });

    test('should be true once a tenant exists', () async {
      const tenant = Tenant(
          id: 't-1',
          name: 'Budi Fashion',
          slug: 'budi-fashion',
          status: TenantStatus.active);
      when(() => tenantService.currentTenant())
          .thenAnswer((_) async => const Result.success(tenant));

      final result = await service.hasCompletedOnboarding();

      expect(result.valueOrNull, isTrue);
    });
  });

  group('provisionStore', () {
    test(
        'should reject provisioning when the subdomain is not available, '
        'without calling the repository', () async {
      when(() => domainService.checkSubdomainAvailability(
            subdomain: any(named: 'subdomain'),
            platformDomain: any(named: 'platformDomain'),
          )).thenAnswer((_) async => const Result.success(false));

      final result = await service.provisionStore(
        idempotencyKey: 'key-1',
        storeName: 'Budi Fashion',
        subdomain: 'taken',
      );

      expect(result.errorOrNull, isA<ConflictError>());
      verifyNever(() => onboardingRepository.provisionMerchant(
            idempotencyKey: any(named: 'idempotencyKey'),
            storeName: any(named: 'storeName'),
            storeSlug: any(named: 'storeSlug'),
            subdomain: any(named: 'subdomain'),
            platformDomain: any(named: 'platformDomain'),
            themePresetSlug: any(named: 'themePresetSlug'),
            planSlug: any(named: 'planSlug'),
          ));
    });

    test(
        'should provision through the repository when the subdomain is available',
        () async {
      when(() => domainService.checkSubdomainAvailability(
            subdomain: any(named: 'subdomain'),
            platformDomain: any(named: 'platformDomain'),
          )).thenAnswer((_) async => const Result.success(true));

      const onboardingResult = OnboardingResult(
        tenantId: 't-1',
        storeId: 's-1',
        domain: 'budi-fashion.laaqo.com',
        role: 'owner',
        onboardingStatus: 'completed',
      );
      when(() => onboardingRepository.provisionMerchant(
            idempotencyKey: any(named: 'idempotencyKey'),
            storeName: any(named: 'storeName'),
            storeSlug: any(named: 'storeSlug'),
            subdomain: any(named: 'subdomain'),
            platformDomain: any(named: 'platformDomain'),
            themePresetSlug: any(named: 'themePresetSlug'),
            planSlug: any(named: 'planSlug'),
          )).thenAnswer((_) async => const Result.success(onboardingResult));

      final result = await service.provisionStore(
        idempotencyKey: 'key-1',
        storeName: 'Budi Fashion',
        subdomain: 'Budi Fashion',
      );

      expect(result.valueOrNull, onboardingResult);
      verify(() => onboardingRepository.provisionMerchant(
            idempotencyKey: 'key-1',
            storeName: 'Budi Fashion',
            storeSlug: 'budi-fashion',
            subdomain: 'budi-fashion',
            platformDomain: platformDomain,
            themePresetSlug: null,
            planSlug: null,
          )).called(1);
    });

    test('retrying with the same idempotencyKey passes it through unchanged',
        () async {
      when(() => domainService.checkSubdomainAvailability(
            subdomain: any(named: 'subdomain'),
            platformDomain: any(named: 'platformDomain'),
          )).thenAnswer((_) async => const Result.success(true));
      when(() => onboardingRepository.provisionMerchant(
            idempotencyKey: any(named: 'idempotencyKey'),
            storeName: any(named: 'storeName'),
            storeSlug: any(named: 'storeSlug'),
            subdomain: any(named: 'subdomain'),
            platformDomain: any(named: 'platformDomain'),
            themePresetSlug: any(named: 'themePresetSlug'),
            planSlug: any(named: 'planSlug'),
          )).thenAnswer(
        (_) async => const Result.failure(NetworkError('Gagal terhubung.')),
      );

      // First attempt fails (e.g. a flaky connection)...
      await service.provisionStore(
        idempotencyKey: 'retry-key',
        storeName: 'Budi Fashion',
        subdomain: 'budi-fashion',
      );
      // ...the caller retries with the SAME key.
      await service.provisionStore(
        idempotencyKey: 'retry-key',
        storeName: 'Budi Fashion',
        subdomain: 'budi-fashion',
      );

      final captured = verify(() => onboardingRepository.provisionMerchant(
            idempotencyKey: captureAny(named: 'idempotencyKey'),
            storeName: any(named: 'storeName'),
            storeSlug: any(named: 'storeSlug'),
            subdomain: any(named: 'subdomain'),
            platformDomain: any(named: 'platformDomain'),
            themePresetSlug: any(named: 'themePresetSlug'),
            planSlug: any(named: 'planSlug'),
          )).captured;

      expect(captured, ['retry-key', 'retry-key']);
    });
  });

  group('loadSummary', () {
    test('should short-circuit and return the first failure encountered',
        () async {
      const error = AuthenticationError('Sesi tidak ditemukan.');
      when(() => tenantService.currentTenant())
          .thenAnswer((_) async => const Result.failure(error));

      final result = await service.loadSummary();

      expect(result.errorOrNull, error);
      verifyNever(() => membershipService.currentMemberships());
    });

    test('should aggregate reads from every sub-service on success', () async {
      const tenant = Tenant(
          id: 't-1',
          name: 'Budi Fashion',
          slug: 'budi-fashion',
          status: TenantStatus.active);
      const store = Store(
        id: 's-1',
        tenantId: 't-1',
        name: 'Budi Fashion',
        slug: 'budi-fashion',
        currency: 'IDR',
        timezone: 'Asia/Jakarta',
        status: StoreStatus.active,
      );

      when(() => tenantService.currentTenant())
          .thenAnswer((_) async => const Result.success(tenant));
      when(() => membershipService.currentMemberships())
          .thenAnswer((_) async => const Result.success([]));
      when(() => storeService.currentStore())
          .thenAnswer((_) async => const Result.success(store));
      when(() => subscriptionService.currentSubscription())
          .thenAnswer((_) async => const Result.success(null));
      when(() => themeService.currentTheme())
          .thenAnswer((_) async => const Result.success(null));
      when(() => storeDefaultsService.currentMainMenu())
          .thenAnswer((_) async => const Result.success(null));

      final result = await service.loadSummary();

      expect(result.valueOrNull?.tenant, tenant);
      expect(result.valueOrNull?.store, store);
    });
  });
}
