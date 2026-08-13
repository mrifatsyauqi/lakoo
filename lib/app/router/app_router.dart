import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/application/auth_providers.dart';
import '../../features/auth/presentation/login_page.dart';
import 'placeholder_page.dart';

/// Route path constants -- reference these instead of raw string literals
/// scattered across features (DEVELOPMENT_RULES_LAKOO_v2.0.md SS11).
abstract final class AppRoutes {
  static const login = '/auth/login';
  static const storefrontHome = '/storefront/home';
  static const dashboardOverview = '/dashboard/overview';
  static const superAdminOverview = '/super-admin/overview';
}

/// Route groups mirror BLUEPRINT_LAKOO_v2.0.md SS53 / ARCHITECTURE_LAKOO_v2.0.md
/// SS11: `/storefront`, `/auth`, `/dashboard`, `/super-admin`.
///
/// Only one representative route per group is wired up in Phase 1 -- the
/// remaining routes (product/:slug, checkout, customers, etc.) are added as
/// their owning feature is implemented in later phases, following each
/// group's existing guard/shell rather than reinventing navigation.
final goRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  // Watching authStateProvider above means this whole provider -- and the
  // GoRouter it returns -- rebuilds on every auth change, which re-evaluates
  // `redirect` against the new state. That is sufficient for Phase 1's
  // single top-level guard; a `refreshListenable` bridge (avoiding a full
  // GoRouter rebuild) can be introduced later if router state preservation
  // becomes necessary once deeper nested navigation exists.
  return GoRouter(
    initialLocation: AppRoutes.storefrontHome,
    redirect: (context, state) {
      final isAuthenticated = authState.valueOrNull != null;
      final isLoggingIn = state.matchedLocation == AppRoutes.login;
      final requiresAuth = state.matchedLocation.startsWith('/dashboard') ||
          state.matchedLocation.startsWith('/super-admin');

      // Session is still resolving (app just started) -- do not redirect yet.
      if (authState.isLoading) return null;

      if (requiresAuth && !isAuthenticated) return AppRoutes.login;
      if (isLoggingIn && isAuthenticated) return AppRoutes.dashboardOverview;
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.storefrontHome,
        builder: (context, state) => const PlaceholderPage(
          title: 'Storefront',
          phase: 'Katalog & storefront hadir di Phase 2 - Catalog & Inventory.',
        ),
      ),
      GoRoute(
        path: AppRoutes.dashboardOverview,
        builder: (context, state) => const PlaceholderPage(
          title: 'Merchant Dashboard',
          phase:
              'Dashboard lengkap hadir setelah Phase 1 - Merchant Onboarding selesai.',
        ),
      ),
      GoRoute(
        path: AppRoutes.superAdminOverview,
        builder: (context, state) => const PlaceholderPage(
          title: 'Super Admin',
          phase:
              'Super Admin lengkap hadir di Phase 8 - Super Admin & Platform Operations.',
        ),
      ),
    ],
  );
});
