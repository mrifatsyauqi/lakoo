import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lakoo/features/dashboard/presentation/dashboard_shell.dart';

GoRouter _buildRouter() {
  return GoRouter(
    initialLocation: '/dashboard/overview',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            DashboardShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/dashboard/overview',
              builder: (context, state) =>
                  const Scaffold(body: Text('Dashboard content')),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/dashboard/orders',
              builder: (context, state) =>
                  const Scaffold(body: Text('Orders content')),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/dashboard/products',
              builder: (context, state) =>
                  const Scaffold(body: Text('Products content')),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/dashboard/more',
              builder: (context, state) =>
                  const Scaffold(body: Text('More content')),
            ),
          ]),
        ],
      ),
    ],
  );
}

void main() {
  testWidgets(
      'should show all four destinations with Dashboard selected by default',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp.router(routerConfig: _buildRouter())),
    );
    await tester.pumpAndSettle();

    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Orders'), findsOneWidget);
    expect(find.text('Products'), findsOneWidget);
    expect(find.text('More'), findsOneWidget);
    expect(find.text('Dashboard content'), findsOneWidget);

    final navBar = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(navBar.selectedIndex, 0);
  });

  testWidgets(
      'tapping a destination should switch branch content and selection',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp.router(routerConfig: _buildRouter())),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Products'));
    await tester.pumpAndSettle();

    expect(find.text('Products content'), findsOneWidget);
    expect(find.text('Dashboard content'), findsNothing);

    final navBar = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(navBar.selectedIndex, 2);
  });

  testWidgets(
      'bottom navigation should not cover the branch content (safe area)',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp.router(routerConfig: _buildRouter())),
    );
    await tester.pumpAndSettle();

    final navBarRect = tester.getRect(find.byType(NavigationBar));
    final contentRect = tester.getRect(find.text('Dashboard content'));

    expect(contentRect.bottom, lessThanOrEqualTo(navBarRect.top));
  });
}
