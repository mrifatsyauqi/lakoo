import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laqoo/app/configuration/app_config.dart';
import 'package:laqoo/app/configuration/app_config_provider.dart';
import 'package:laqoo/app/configuration/environment.dart';
import 'package:laqoo/core/error/app_error.dart';
import 'package:laqoo/core/error/result.dart';
import 'package:laqoo/core/utils/view_state.dart';
import 'package:laqoo/features/domains/application/domain_providers.dart';
import 'package:laqoo/features/domains/domain/domain_repository.dart';
import 'package:laqoo/features/onboarding/application/onboarding_flow_controller.dart';
import 'package:laqoo/features/onboarding/application/onboarding_form_state.dart';
import 'package:laqoo/features/onboarding/application/onboarding_providers.dart';
import 'package:laqoo/features/onboarding/domain/entities/onboarding_result.dart';
import 'package:laqoo/features/onboarding/domain/onboarding_repository.dart';
import 'package:laqoo/features/store/application/store_providers.dart';
import 'package:laqoo/features/store/domain/store_defaults_repository.dart';
import 'package:laqoo/features/store/domain/store_repository.dart';
import 'package:laqoo/features/subscription/application/subscription_providers.dart';
import 'package:laqoo/features/subscription/domain/subscription_repository.dart';
import 'package:laqoo/features/tenant/application/tenant_providers.dart';
import 'package:laqoo/features/tenant/domain/tenant_repository.dart';
import 'package:laqoo/features/theme/application/theme_providers.dart';
import 'package:laqoo/features/theme/domain/entities/theme_preset.dart';
import 'package:laqoo/features/theme/domain/theme_repository.dart';
import 'package:mocktail/mocktail.dart';

class _MockDomainRepository extends Mock implements DomainRepository {}

class _MockThemeRepository extends Mock implements ThemeRepository {}

class _MockOnboardingRepository extends Mock implements OnboardingRepository {}

class _MockTenantRepository extends Mock implements TenantRepository {}

class _MockStoreRepository extends Mock implements StoreRepository {}

class _MockStoreDefaultsRepository extends Mock
    implements StoreDefaultsRepository {}

class _MockSubscriptionRepository extends Mock
    implements SubscriptionRepository {}

const _testConfig = AppConfig(
  environment: Environment.development,
  apiBaseUrl: 'http://localhost:8080/api/v1',
  supabaseUrl: 'https://test.supabase.co',
  supabaseAnonKey: 'test-anon-key',
  platformStoreDomain: 'laaqo.com',
);

void main() {
  late _MockDomainRepository domainRepository;
  late _MockThemeRepository themeRepository;
  late _MockOnboardingRepository onboardingRepository;
  late ProviderContainer container;

  setUp(() {
    domainRepository = _MockDomainRepository();
    themeRepository = _MockThemeRepository();
    onboardingRepository = _MockOnboardingRepository();

    // MerchantOnboardingService wires all seven sub-services at once, so
    // every repository it (transitively) depends on needs an override here
    // -- even the ones this test's assertions never touch -- otherwise
    // building it reaches for the real Supabase-backed implementation.
    container = ProviderContainer(overrides: [
      appConfigProvider.overrideWithValue(_testConfig),
      domainRepositoryProvider.overrideWithValue(domainRepository),
      themeRepositoryProvider.overrideWithValue(themeRepository),
      onboardingRepositoryProvider.overrideWithValue(onboardingRepository),
      tenantRepositoryProvider.overrideWithValue(_MockTenantRepository()),
      storeRepositoryProvider.overrideWithValue(_MockStoreRepository()),
      storeDefaultsRepositoryProvider
          .overrideWithValue(_MockStoreDefaultsRepository()),
      subscriptionRepositoryProvider
          .overrideWithValue(_MockSubscriptionRepository()),
    ]);
    addTearDown(container.dispose);
  });

  OnboardingFlowController controller() =>
      container.read(onboardingFlowControllerProvider.notifier);

  OnboardingFormState state() =>
      container.read(onboardingFlowControllerProvider);

  group('form input', () {
    test('should preserve store name and category as the merchant types', () {
      controller().setStoreName('Budi Fashion');
      controller().setStoreCategory('Fashion Wanita');

      expect(state().storeName, 'Budi Fashion');
      expect(state().storeCategory, 'Fashion Wanita');
    });

    test('should slugify the subdomain as it is typed and reset availability',
        () {
      controller().setSubdomain('Budi Fashion');

      expect(state().subdomain, 'budi-fashion');
      expect(state().subdomainAvailability, SubdomainAvailability.idle);
    });
  });

  group('checkSubdomainAvailability', () {
    test('should mark short input as invalid without a network call', () async {
      controller().setSubdomain('ab');
      await controller().checkSubdomainAvailability();

      expect(state().subdomainAvailability, SubdomainAvailability.invalid);
      verifyNever(() => domainRepository.checkSubdomainAvailability(
            subdomain: any(named: 'subdomain'),
            platformDomain: any(named: 'platformDomain'),
          ));
    });

    test('should reject reserved subdomains without a network call', () async {
      controller().setSubdomain('admin');
      await controller().checkSubdomainAvailability();

      expect(state().subdomainAvailability, SubdomainAvailability.invalid);
      verifyNever(() => domainRepository.checkSubdomainAvailability(
            subdomain: any(named: 'subdomain'),
            platformDomain: any(named: 'platformDomain'),
          ));
    });

    test('should mark the subdomain available on a true server response',
        () async {
      when(() => domainRepository.checkSubdomainAvailability(
            subdomain: any(named: 'subdomain'),
            platformDomain: any(named: 'platformDomain'),
          )).thenAnswer((_) async => const Result.success(true));

      controller().setSubdomain('budi-fashion');
      await controller().checkSubdomainAvailability();

      expect(state().subdomainAvailability, SubdomainAvailability.available);
      expect(state().canContinueFromUrlStep, isTrue);
    });

    test('should mark the subdomain taken on a false server response',
        () async {
      when(() => domainRepository.checkSubdomainAvailability(
            subdomain: any(named: 'subdomain'),
            platformDomain: any(named: 'platformDomain'),
          )).thenAnswer((_) async => const Result.success(false));

      controller().setSubdomain('budi-fashion');
      await controller().checkSubdomainAvailability();

      expect(state().subdomainAvailability, SubdomainAvailability.taken);
      expect(state().canContinueFromUrlStep, isFalse);
    });

    test('should surface a repository failure as the error state', () async {
      when(() => domainRepository.checkSubdomainAvailability(
                subdomain: any(named: 'subdomain'),
                platformDomain: any(named: 'platformDomain'),
              ))
          .thenAnswer((_) async =>
              const Result.failure(NetworkError('Tidak ada koneksi.')));

      controller().setSubdomain('budi-fashion');
      await controller().checkSubdomainAvailability();

      expect(state().subdomainAvailability, SubdomainAvailability.error);
    });
  });

  group('theme presets', () {
    test('should load presets and default-select the first one', () async {
      const presets = [
        ThemePreset(
            id: 'p-1', slug: 'minimal', name: 'Minimal', defaultConfig: {}),
        ThemePreset(
            id: 'p-2', slug: 'fashion', name: 'Fashion', defaultConfig: {}),
      ];
      when(() => themeRepository.listPresets())
          .thenAnswer((_) async => const Result.success(presets));

      await controller().loadThemePresets();

      expect(state().themePresets, const ViewState.success(presets));
      expect(state().selectedThemeSlug, 'minimal');
    });

    test('selectTheme should update the selected slug', () async {
      const presets = [
        ThemePreset(
            id: 'p-1', slug: 'minimal', name: 'Minimal', defaultConfig: {}),
        ThemePreset(
            id: 'p-2', slug: 'fashion', name: 'Fashion', defaultConfig: {}),
      ];
      when(() => themeRepository.listPresets())
          .thenAnswer((_) async => const Result.success(presets));
      await controller().loadThemePresets();

      controller().selectTheme('fashion');

      expect(state().selectedThemeSlug, 'fashion');
    });
  });

  group('provision', () {
    test('should transition loading -> success and store the result', () async {
      when(() => domainRepository.checkSubdomainAvailability(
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

      controller().setStoreName('Budi Fashion');
      controller().setSubdomain('budi-fashion');

      final future = controller().provision();
      expect(state().provisioning, const ViewState<OnboardingResult>.loading());

      await future;

      expect(state().provisioning, const ViewState.success(onboardingResult));
    });

    test('retrying after a failure reuses the same idempotency key', () async {
      when(() => domainRepository.checkSubdomainAvailability(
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
              ))
          .thenAnswer((_) async =>
              const Result.failure(NetworkError('Gagal terhubung.')));

      controller().setStoreName('Budi Fashion');
      controller().setSubdomain('budi-fashion');
      final keyBeforeRetry = state().idempotencyKey;

      await controller().provision();
      expect(state().provisioning, isA<ViewError<OnboardingResult>>());

      await controller().provision();

      expect(state().idempotencyKey, keyBeforeRetry);
      final captured = verify(() => onboardingRepository.provisionMerchant(
            idempotencyKey: captureAny(named: 'idempotencyKey'),
            storeName: any(named: 'storeName'),
            storeSlug: any(named: 'storeSlug'),
            subdomain: any(named: 'subdomain'),
            platformDomain: any(named: 'platformDomain'),
            themePresetSlug: any(named: 'themePresetSlug'),
            planSlug: any(named: 'planSlug'),
          )).captured;
      expect(captured, [keyBeforeRetry, keyBeforeRetry]);
    });
  });
}
