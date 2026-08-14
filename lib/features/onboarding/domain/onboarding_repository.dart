import '../../../core/error/result.dart';
import 'entities/onboarding_result.dart';

/// Wraps the atomic merchant-provisioning write path
/// (`provision_merchant_onboarding`, MERCHANT_ONBOARDING_LAKOO_v2.0.md).
/// The client must not submit an authoritative `tenant_id`, `owner_user_id`,
/// or role -- the authenticated caller always becomes the owner.
///
/// The platform root domain is never hardcoded here -- callers supply it
/// from `AppConfig`.
abstract interface class OnboardingRepository {
  /// Idempotent: repeated calls with the same [idempotencyKey] return the
  /// same response as the original successful attempt rather than
  /// re-provisioning (DATABASE_SCHEMA_LAKOO_v2.0.md SS52,
  /// `scope = merchant_onboarding`).
  Future<Result<OnboardingResult>> provisionMerchant({
    required String idempotencyKey,
    required String storeName,
    required String storeSlug,
    required String subdomain,
    required String platformDomain,
    String? themePresetSlug,
    String? planSlug,
  });
}
