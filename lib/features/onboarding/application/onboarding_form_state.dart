import 'package:equatable/equatable.dart';

import '../../../core/utils/view_state.dart';
import '../../theme/domain/entities/theme_preset.dart';
import '../domain/entities/onboarding_result.dart';

/// Client-side format check only (PROMPT_02 SS14: "Client validation is not
/// authoritative"). [taken]/[available] come from the server via
/// `check_subdomain_availability`.
enum SubdomainAvailability { idle, checking, available, taken, invalid, error }

/// Preserves the merchant's onboarding form input and progress across
/// screen navigation (PROMPT_02 SS31 "Form State": preserve input during
/// navigation, preserve state during retry).
class OnboardingFormState extends Equatable {
  const OnboardingFormState({
    required this.idempotencyKey,
    this.storeName = '',
    this.storeCategory = '',
    this.subdomain = '',
    this.subdomainAvailability = SubdomainAvailability.idle,
    this.subdomainMessage,
    this.selectedThemeSlug,
    this.themePresets = const ViewState.initial(),
    this.provisioning = const ViewState.initial(),
  });

  final String idempotencyKey;
  final String storeName;
  final String storeCategory;
  final String subdomain;
  final SubdomainAvailability subdomainAvailability;
  final String? subdomainMessage;
  final String? selectedThemeSlug;
  final ViewState<List<ThemePreset>> themePresets;
  final ViewState<OnboardingResult> provisioning;

  bool get canContinueFromUrlStep =>
      subdomainAvailability == SubdomainAvailability.available;

  OnboardingFormState copyWith({
    String? storeName,
    String? storeCategory,
    String? subdomain,
    SubdomainAvailability? subdomainAvailability,
    String? Function()? subdomainMessage,
    String? Function()? selectedThemeSlug,
    ViewState<List<ThemePreset>>? themePresets,
    ViewState<OnboardingResult>? provisioning,
  }) {
    return OnboardingFormState(
      idempotencyKey: idempotencyKey,
      storeName: storeName ?? this.storeName,
      storeCategory: storeCategory ?? this.storeCategory,
      subdomain: subdomain ?? this.subdomain,
      subdomainAvailability:
          subdomainAvailability ?? this.subdomainAvailability,
      subdomainMessage:
          subdomainMessage != null ? subdomainMessage() : this.subdomainMessage,
      selectedThemeSlug: selectedThemeSlug != null
          ? selectedThemeSlug()
          : this.selectedThemeSlug,
      themePresets: themePresets ?? this.themePresets,
      provisioning: provisioning ?? this.provisioning,
    );
  }

  @override
  List<Object?> get props => [
        idempotencyKey,
        storeName,
        storeCategory,
        subdomain,
        subdomainAvailability,
        subdomainMessage,
        selectedThemeSlug,
        themePresets,
        provisioning,
      ];
}
