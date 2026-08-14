import '../../../core/error/result.dart';
import '../domain/entities/store.dart';
import '../domain/store_repository.dart';

/// `StoreService` -- read-oriented application-layer facade over
/// [StoreRepository], used by the onboarding summary and the merchant
/// dashboard's store context.
class StoreService {
  StoreService(this._repository);

  final StoreRepository _repository;

  Future<Result<Store?>> currentStore() => _repository.currentStore();
}
