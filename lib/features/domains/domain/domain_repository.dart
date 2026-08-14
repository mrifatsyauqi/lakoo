import '../../../core/error/result.dart';
import '../../store/domain/entities/store_context.dart';

/// Backs `DomainService` (MERCHANT_ONBOARDING_LAKOO_v2.0.md,
/// PROMPT_02_TENANT_STORE_IMPLEMENTATION_LAKOO_v1.01.md SS-DomainService):
/// subdomain availability checking during onboarding, and the public Store
/// Resolver used to turn a hostname into a [StoreContext]
/// (API_SPEC_LAKOO_v2.0.md "Resolve Store by Host").
///
/// The platform root domain (e.g. `lakoo.app`) is never hardcoded here or
/// in any implementation -- callers must supply it from `AppConfig`.
abstract interface class DomainRepository {
  /// Whether `{subdomain}.{platformDomain}` is free to claim. Never leaks
  /// which store owns a taken subdomain -- returns only a boolean.
  Future<Result<bool>> checkSubdomainAvailability({
    required String subdomain,
    required String platformDomain,
  });

  /// Resolves a hostname (subdomain or custom domain) to its public
  /// [StoreContext]. No authentication required -- must work for anonymous
  /// customers.
  Future<Result<StoreContext>> resolveStoreByHost(String host);
}
