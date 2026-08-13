import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/storage_provider.dart';
import '../data/supabase_auth_repository.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_user.dart';

/// Swappable for tests via `ProviderScope(overrides: [...])`
/// (ARCHITECTURE_LAKOO_v2.0.md SS46).
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return SupabaseAuthRepository(tokenStorage: ref.watch(tokenStorageProvider));
});

/// Reactive current-session user; `null` when signed out.
///
/// Drives router redirects (`app/router`) and any auth-gated UI. Kept
/// separate from feature-specific controllers so unrelated widgets don't
/// rebuild on login-form state (DEVELOPMENT_RULES_LAKOO_v2.0.md SS9).
final authStateProvider = StreamProvider<AuthUser?>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return repository.authStateChanges();
});
