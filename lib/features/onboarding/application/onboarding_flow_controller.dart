import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/utils/slug.dart';
import '../../../core/utils/view_state.dart';
import '../../theme/application/theme_providers.dart';
import 'onboarding_form_state.dart';
import 'onboarding_providers.dart';

/// Subdomains reserved for platform use -- never issuable to a merchant
/// (PROMPT_02 SS14 "Respect reserved/system subdomains"). Server-side
/// uniqueness is still authoritative; this is a fast client-side rejection.
const _reservedSubdomains = {
  'www',
  'api',
  'app',
  'admin',
  'dashboard',
  'mail',
  'ftp',
  'staging',
  'static',
  'cdn',
  'assets',
  'support',
  'help',
  'blog',
  'status',
  'laqoo',
  'laaqo',
};

final _subdomainPattern = RegExp(r'^[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?$');

/// Drives the Create Store -> Choose URL -> Choose Theme -> Provision ->
/// Store Ready onboarding flow, preserving input across screens
/// (PROMPT_02 SS31).
class OnboardingFlowController extends Notifier<OnboardingFormState> {
  @override
  OnboardingFormState build() {
    return OnboardingFormState(idempotencyKey: const Uuid().v4());
  }

  void setStoreName(String value) {
    state = state.copyWith(storeName: value);
  }

  void setStoreCategory(String value) {
    state = state.copyWith(storeCategory: value);
  }

  void setSubdomain(String value) {
    state = state.copyWith(
      subdomain: slugify(value),
      subdomainAvailability: SubdomainAvailability.idle,
      subdomainMessage: () => null,
    );
  }

  /// Called by the Choose URL screen after its debounce timer fires.
  Future<void> checkSubdomainAvailability() async {
    final subdomain = state.subdomain;

    if (subdomain.isEmpty) {
      state = state.copyWith(
        subdomainAvailability: SubdomainAvailability.idle,
        subdomainMessage: () => null,
      );
      return;
    }

    if (subdomain.length < 3 || !_subdomainPattern.hasMatch(subdomain)) {
      state = state.copyWith(
        subdomainAvailability: SubdomainAvailability.invalid,
        subdomainMessage: () =>
            'URL harus 3-63 karakter, huruf kecil, angka, dan tanda hubung.',
      );
      return;
    }

    if (_reservedSubdomains.contains(subdomain)) {
      state = state.copyWith(
        subdomainAvailability: SubdomainAvailability.invalid,
        subdomainMessage: () => 'URL ini dicadangkan untuk platform.',
      );
      return;
    }

    state =
        state.copyWith(subdomainAvailability: SubdomainAvailability.checking);

    final service = ref.read(merchantOnboardingServiceProvider);
    final result = await service.isSubdomainAvailable(subdomain);

    // The subdomain may have changed while the request was in flight.
    if (state.subdomain != subdomain) return;

    result.fold(
      (isAvailable) {
        state = state.copyWith(
          subdomainAvailability: isAvailable
              ? SubdomainAvailability.available
              : SubdomainAvailability.taken,
          subdomainMessage: () =>
              isAvailable ? null : 'URL ini sudah digunakan toko lain.',
        );
      },
      (error) {
        state = state.copyWith(
          subdomainAvailability: SubdomainAvailability.error,
          subdomainMessage: () => error.message,
        );
      },
    );
  }

  Future<void> loadThemePresets() async {
    if (state.themePresets is ViewSuccess) return;
    state = state.copyWith(themePresets: const ViewState.loading());
    final service = ref.read(themeServiceProvider);
    final result = await service.listPresets();
    result.fold(
      (presets) {
        state = state.copyWith(
          themePresets: ViewState.success(presets),
          selectedThemeSlug: () =>
              state.selectedThemeSlug ??
              (presets.isEmpty ? null : presets.first.slug),
        );
      },
      (error) {
        state = state.copyWith(themePresets: ViewState.error(error));
      },
    );
  }

  void selectTheme(String slug) {
    state = state.copyWith(selectedThemeSlug: () => slug);
  }

  Future<void> provision() async {
    state = state.copyWith(provisioning: const ViewState.loading());
    final service = ref.read(merchantOnboardingServiceProvider);
    final result = await service.provisionStore(
      idempotencyKey: state.idempotencyKey,
      storeName: state.storeName,
      subdomain: state.subdomain,
      themePresetSlug: state.selectedThemeSlug,
    );
    result.fold(
      (onboardingResult) {
        state =
            state.copyWith(provisioning: ViewState.success(onboardingResult));
      },
      (error) {
        state = state.copyWith(provisioning: ViewState.error(error));
      },
    );
  }
}

final onboardingFlowControllerProvider =
    NotifierProvider<OnboardingFlowController, OnboardingFormState>(
        OnboardingFlowController.new);
