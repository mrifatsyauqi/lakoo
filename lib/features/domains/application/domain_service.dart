import '../../../core/error/result.dart';
import '../../store/domain/entities/store_context.dart';
import '../domain/domain_repository.dart';

/// `DomainService` -- application-layer facade over [DomainRepository]:
/// subdomain availability checking during onboarding (the "ChooseURL"
/// step) and the public Store Resolver used by the storefront.
///
/// [platformDomain] is injected by the caller (from `AppConfig`) so the
/// platform root domain is never hardcoded here (PROMPT_02 SS13).
class DomainService {
  DomainService(this._repository);

  final DomainRepository _repository;

  Future<Result<bool>> checkSubdomainAvailability({
    required String subdomain,
    required String platformDomain,
  }) {
    return _repository.checkSubdomainAvailability(
      subdomain: subdomain,
      platformDomain: platformDomain,
    );
  }

  Future<Result<StoreContext>> resolveStoreByHost(String host) {
    return _repository.resolveStoreByHost(host);
  }
}
