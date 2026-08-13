import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/design_system/lakoo_theme.dart';
import 'router/app_router.dart';

/// Application root widget. Composition only -- no business logic
/// (ARCHITECTURE_LAKOO_v2.0.md SS5).
class LakooApp extends ConsumerWidget {
  const LakooApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(goRouterProvider);

    return MaterialApp.router(
      title: 'Lakoo',
      debugShowCheckedModeBanner: false,
      theme: LakooTheme.light(),
      routerConfig: router,
    );
  }
}
