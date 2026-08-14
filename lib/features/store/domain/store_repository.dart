import '../../../core/error/result.dart';
import 'entities/store.dart';

/// Authenticated, tenant-scoped store access. Presentation/application code
/// depends only on this interface, never on Supabase directly.
abstract interface class StoreRepository {
  /// The current authenticated user's store, or `null` if onboarding has
  /// not been completed yet.
  Future<Result<Store?>> currentStore();
}
