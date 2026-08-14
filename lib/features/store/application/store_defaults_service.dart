import '../../../core/error/result.dart';
import '../domain/entities/menu.dart';
import '../domain/store_defaults_repository.dart';

/// `StoreDefaultsService` -- read-oriented application-layer facade over
/// the store-defaults content (default navigation menu) provisioned during
/// onboarding.
class StoreDefaultsService {
  StoreDefaultsService(this._repository);

  final StoreDefaultsRepository _repository;

  Future<Result<Menu?>> currentMainMenu() => _repository.currentMainMenu();
}
