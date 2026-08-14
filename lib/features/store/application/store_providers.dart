import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/result.dart';
import '../data/supabase_store_defaults_repository.dart';
import '../data/supabase_store_repository.dart';
import '../domain/entities/store.dart';
import '../domain/store_defaults_repository.dart';
import '../domain/store_repository.dart';
import 'store_defaults_service.dart';
import 'store_service.dart';

final storeRepositoryProvider = Provider<StoreRepository>((ref) {
  return SupabaseStoreRepository();
});

final storeServiceProvider = Provider<StoreService>((ref) {
  return StoreService(ref.watch(storeRepositoryProvider));
});

/// The authenticated merchant's current store -- backs the dashboard's
/// [StoreSwitcher] foundation (PROMPT_02 SS21) and app bar/header context.
final currentStoreProvider = FutureProvider.autoDispose<Result<Store?>>((ref) {
  final service = ref.watch(storeServiceProvider);
  return service.currentStore();
});

final storeDefaultsRepositoryProvider =
    Provider<StoreDefaultsRepository>((ref) {
  return SupabaseStoreDefaultsRepository();
});

final storeDefaultsServiceProvider = Provider<StoreDefaultsService>((ref) {
  return StoreDefaultsService(ref.watch(storeDefaultsRepositoryProvider));
});
