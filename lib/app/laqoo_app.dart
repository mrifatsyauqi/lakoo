import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/design_system/laqoo_theme.dart';
import 'router/app_router.dart';

/// Application root widget. Composition only -- no business logic
/// (ARCHITECTURE_LAQOO_v2.0.md SS5).
class LaqooApp extends ConsumerWidget {
  const LaqooApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(goRouterProvider);

    return MaterialApp.router(
      title: 'Laqoo',
      debugShowCheckedModeBanner: false,
      theme: LaqooTheme.light(),
      routerConfig: router,
    );
  }
}
