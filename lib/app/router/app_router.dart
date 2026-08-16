import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/application/auth_providers.dart';
import '../../features/auth/presentation/auth_callback_error_page.dart';
import '../../features/auth/presentation/login_page.dart';
import '../../features/auth/presentation/register_page.dart';
import '../../features/auth/presentation/verify_email_page.dart';
import '../../features/auth/presentation/welcome_page.dart';
import '../../features/dashboard/presentation/dashboard_overview_page.dart';
import '../../features/dashboard/presentation/dashboard_shell.dart';
import '../../features/dashboard/presentation/more_page.dart';
import '../../features/onboarding/application/onboarding_providers.dart';
import '../../features/onboarding/presentation/choose_theme_page.dart';
import '../../features/onboarding/presentation/choose_url_page.dart';
import '../../features/onboarding/presentation/create_store_page.dart';
import '../../features/onboarding/presentation/provisioning_page.dart';
import '../../features/onboarding/presentation/store_ready_page.dart';
import 'auth_callback_redirect.dart';
import 'placeholder_page.dart';

/// Route path constants -- reference these instead of raw string literals
/// scattered across features (DEVELOPMENT_RULES_LAAQO_v2.0.md SS11).
abstract final class AppRoutes {
  static const welcome = '/auth/welcome';
  static const login = '/auth/login';
  static const register = '/auth/register';
  static const verifyEmail = '/auth/verify-email';
  static const authCallback = '/auth/callback';

  static const storefrontHome = '/storefront/home';

  static const onboardingCreateStore = '/onboarding/create-store';
  static const onboardingChooseUrl = '/onboarding/choose-url';
  static const onboardingChooseTheme = '/onboarding/choose-theme';
  static const onboardingProvisioning = '/onboarding/provisioning';
  static const onboardingStoreReady = '/onboarding/store-ready';

  static const dashboardOverview = '/dashboard/overview';
  static const dashboardOrders = '/dashboard/orders';
  static const dashboardProducts = '/dashboard/products';
  static const dashboardMore = '/dashboard/more';

  static const superAdminOverview = '/super-admin/overview';
}

/// Route groups mirror BLUEPRINT_LAAQO_v2.0.md SS53 / ARCHITECTURE_LAAQO_v2.0.md
/// SS11: `/storefront`, `/auth`, `/onboarding`, `/dashboard`, `/super-admin`.
///
/// Only representative routes for each group's Phase 1/2-ready screens are
/// wired up -- remaining routes (product/:slug, checkout, customers, etc.)
/// are added as their owning feature is implemented in later phases,
/// following each group's existing guard/shell rather than reinventing
/// navigation (PROMPT_02 SS30: "Do not create a second router").
final goRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);
  final onboardingStatus = ref.watch(onboardingStatusProvider);

  // Watching these providers means the whole GoRouter rebuilds on every
  // auth/onboarding-status change, which re-evaluates `redirect` against the
  // new state -- see Phase 1's comment on this tradeoff (still accepted for
  // Phase 2's guard complexity; revisit with `refreshListenable` if deeper
  // nested navigation needs router state preservation).
  return GoRouter(
    initialLocation: AppRoutes.welcome,
    redirect: (context, state) {
      // Supabase Auth confirmation-link errors land on the app's real
      // (pre-hash) URL as plain query parameters -- see
      // auth_callback_redirect.dart. Must be checked first, before this
      // app's own auth/onboarding logic, so the error is never silently
      // dropped by treating the URL as a normal unauthenticated route.
      final callbackRedirect = authCallbackRedirect(
        baseUri: Uri.base,
        hashUri: state.uri,
        matchedLocation: state.matchedLocation,
      );
      if (callbackRedirect != null) return callbackRedirect;

      // Session is still resolving (app just started) -- do not redirect yet.
      if (authState.isLoading) return null;

      final isAuthenticated = authState.valueOrNull != null;
      final loc = state.matchedLocation;
      final isAuthRoute = loc.startsWith('/auth');
      final isOnboardingRoute = loc.startsWith('/onboarding');
      final requiresAuth = loc.startsWith('/dashboard') ||
          loc.startsWith('/super-admin') ||
          isOnboardingRoute;

      if (requiresAuth && !isAuthenticated) return AppRoutes.welcome;

      // Unauthenticated and browsing an open route (/auth, /storefront):
      // no redirect -- the public storefront must stay open to anonymous
      // customers (PROMPT_02 SS15 Store Resolver).
      if (!isAuthenticated) return null;

      // Authenticated from here on. Onboarding status still resolving --
      // do not redirect yet (mirrors the authState.isLoading guard above).
      if (onboardingStatus.isLoading) return null;

      final hasStore = onboardingStatus.valueOrNull ?? false;

      if (!hasStore) {
        if (isOnboardingRoute) return null;
        if (loc.startsWith('/dashboard') || isAuthRoute) {
          return AppRoutes.onboardingCreateStore;
        }
        return null;
      }

      // Has a store: onboarding is done, auth screens are pointless.
      if (isOnboardingRoute || isAuthRoute) return AppRoutes.dashboardOverview;
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.welcome,
        builder: (context, state) => const WelcomePage(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: AppRoutes.verifyEmail,
        builder: (context, state) => VerifyEmailPage(
          email: state.uri.queryParameters['email'] ?? '',
        ),
      ),
      GoRoute(
        path: AppRoutes.authCallback,
        builder: (context, state) => AuthCallbackErrorPage(
          error: state.uri.queryParameters['error'],
          errorCode: state.uri.queryParameters['error_code'],
          email: state.uri.queryParameters['email'],
        ),
      ),
      GoRoute(
        path: AppRoutes.storefrontHome,
        builder: (context, state) => const PlaceholderPage(
          title: 'Storefront',
          phase: 'Katalog & storefront hadir di Phase 3 - Catalog & Inventory.',
        ),
      ),
      GoRoute(
        path: AppRoutes.onboardingCreateStore,
        builder: (context, state) => const CreateStorePage(),
      ),
      GoRoute(
        path: AppRoutes.onboardingChooseUrl,
        builder: (context, state) => const ChooseUrlPage(),
      ),
      GoRoute(
        path: AppRoutes.onboardingChooseTheme,
        builder: (context, state) => const ChooseThemePage(),
      ),
      GoRoute(
        path: AppRoutes.onboardingProvisioning,
        builder: (context, state) => const ProvisioningPage(),
      ),
      GoRoute(
        path: AppRoutes.onboardingStoreReady,
        builder: (context, state) => const StoreReadyPage(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            DashboardShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.dashboardOverview,
              builder: (context, state) => const DashboardOverviewPage(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.dashboardOrders,
              builder: (context, state) => const PlaceholderPage(
                title: 'Pesanan',
                phase:
                    'Manajemen pesanan hadir di Phase 4 - Orders & Checkout.',
              ),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.dashboardProducts,
              builder: (context, state) => const PlaceholderPage(
                title: 'Produk',
                phase:
                    'Manajemen produk hadir di Phase 3 - Catalog & Inventory.',
              ),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.dashboardMore,
              builder: (context, state) => const MorePage(),
            ),
          ]),
        ],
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
