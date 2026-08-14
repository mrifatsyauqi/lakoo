import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/design_system/laaqo_theme.dart';
import 'router/app_router.dart';

/// Application root widget. Composition only -- no business logic
/// (ARCHITECTURE_LAAQO_v2.0.md SS5).
class LaaqoApp extends ConsumerWidget {
  const LaaqoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(goRouterProvider);

    return MaterialApp.router(
      title: 'Laaqo',
      debugShowCheckedModeBanner: false,
      theme: LaaqoTheme.light(),
      routerConfig: router,
    );
  }
}
