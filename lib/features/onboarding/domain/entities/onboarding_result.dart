import 'package:equatable/equatable.dart';

/// Result of a successful (or idempotently-replayed) merchant provisioning
/// call, mirroring the response of `provision_merchant_onboarding`
/// (API_SPEC_LAQOO_v2.0.md "Merchant Onboarding").
class OnboardingResult extends Equatable {
  const OnboardingResult({
    required this.tenantId,
    required this.storeId,
    required this.domain,
    required this.role,
    required this.onboardingStatus,
    this.themeId,
    this.subscriptionId,
  });

  final String tenantId;
  final String storeId;
  final String domain;
  final String role;
  final String onboardingStatus;
  final String? themeId;
  final String? subscriptionId;

  @override
  List<Object?> get props => [
        tenantId,
        storeId,
        domain,
        role,
        onboardingStatus,
        themeId,
        subscriptionId,
      ];
}
