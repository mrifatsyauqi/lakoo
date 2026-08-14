import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:laaqo/app/router/app_router.dart';
import 'package:laaqo/core/error/app_error.dart';
import 'package:laaqo/core/error/result.dart';
import 'package:laaqo/features/onboarding/application/onboarding_providers.dart';
import 'package:laaqo/features/onboarding/domain/entities/onboarding_summary.dart';
import 'package:laaqo/features/onboarding/presentation/store_ready_page.dart';
import 'package:laaqo/features/store/domain/entities/store.dart';

const _store = Store(
  id: 's-1',
  tenantId: 't-1',
  name: 'Budi Fashion',
  slug: 'budi-fashion',
  currency: 'IDR',
  timezone: 'Asia/Jakarta',
  status: StoreStatus.active,
);

GoRouter _buildRouter() {
  return GoRouter(
    initialLocation: AppRoutes.onboardingStoreReady,
    routes: [
      GoRoute(
        path: AppRoutes.onboardingStoreReady,
        builder: (context, state) => const StoreReadyPage(),
      ),
      GoRoute(
        path: AppRoutes.storefrontHome,
        builder: (context, state) =>
            const Scaffold(body: Text('Storefront placeholder')),
      ),
      GoRoute(
        path: AppRoutes.dashboardOverview,
        builder: (context, state) =>
            const Scaffold(body: Text('Dashboard overview')),
      ),
    ],
  );
}

void main() {
  testWidgets('should show the store name and both CTAs', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          onboardingSummaryProvider.overrideWith(
            (ref) async =>
                const Result.success(OnboardingSummary(store: _store)),
          ),
        ],
        child: MaterialApp.router(routerConfig: _buildRouter()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Budi Fashion'), findsOneWidget);
    expect(find.text('Buka Toko Saya'), findsOneWidget);
    expect(find.text('Ke Dashboard'), findsOneWidget);
  });

  testWidgets('"Buka Toko Saya" should open the storefront route',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          onboardingSummaryProvider.overrideWith(
            (ref) async =>
                const Result.success(OnboardingSummary(store: _store)),
          ),
        ],
        child: MaterialApp.router(routerConfig: _buildRouter()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Buka Toko Saya'));
    await tester.pumpAndSettle();

    expect(find.text('Storefront placeholder'), findsOneWidget);
  });

  testWidgets('"Ke Dashboard" should open the dashboard route', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          onboardingSummaryProvider.overrideWith(
            (ref) async =>
                const Result.success(OnboardingSummary(store: _store)),
          ),
        ],
        child: MaterialApp.router(routerConfig: _buildRouter()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ke Dashboard'));
    await tester.pumpAndSettle();

    expect(find.text('Dashboard overview'), findsOneWidget);
  });

  testWidgets('should show a fallback CTA when the summary read fails',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          onboardingSummaryProvider.overrideWith(
            (ref) async => const Result.failure(
              NotFoundError('Data tidak ditemukan.'),
            ),
          ),
        ],
        child: MaterialApp.router(routerConfig: _buildRouter()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Buka Dashboard'), findsOneWidget);
    await tester.tap(find.text('Buka Dashboard'));
    await tester.pumpAndSettle();

    expect(find.text('Dashboard overview'), findsOneWidget);
  });
}
