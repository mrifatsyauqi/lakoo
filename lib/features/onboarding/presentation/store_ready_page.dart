import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../core/design_system/tokens/spacing_tokens.dart';
import '../../../core/design_system/tokens/typography_tokens.dart';
import '../../../core/design_system/widgets/lakoo_button.dart';
import '../application/onboarding_providers.dart';

/// Screen 18 "Store Ready" (PROMPT_02 SS18, SS24 "Dashboard First Entry"
/// preamble: "Welcome to Lakoo / Your store is ready").
class StoreReadyPage extends ConsumerWidget {
  const StoreReadyPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(onboardingSummaryProvider);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(LakooSpacing.xl),
            child: summaryAsync.when(
              loading: () => const CircularProgressIndicator(),
              error: (error, stack) => Text('$error'),
              data: (result) => result.fold(
                (summary) => Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.check_circle,
                        size: 56, color: Colors.green),
                    const SizedBox(height: LakooSpacing.md),
                    const Text('Selamat datang di Lakoo',
                        style: LakooTypography.heading1,
                        textAlign: TextAlign.center),
                    const SizedBox(height: LakooSpacing.xs),
                    Text('Toko ${summary.store?.name ?? ''} sudah siap.',
                        style: LakooTypography.bodySecondary,
                        textAlign: TextAlign.center),
                    const SizedBox(height: LakooSpacing.xl),
                    LakooButton(
                      label: 'Kustomisasi Toko',
                      onPressed: () => context.go(AppRoutes.dashboardOverview),
                    ),
                  ],
                ),
                (error) => Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(error.message, textAlign: TextAlign.center),
                    const SizedBox(height: LakooSpacing.md),
                    LakooButton(
                      label: 'Buka Dashboard',
                      onPressed: () => context.go(AppRoutes.dashboardOverview),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
