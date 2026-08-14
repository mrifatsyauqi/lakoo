import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../core/design_system/tokens/color_tokens.dart';
import '../../../core/design_system/tokens/spacing_tokens.dart';
import '../../../core/design_system/tokens/typography_tokens.dart';
import '../../../core/design_system/widgets/laqoo_button.dart';
import '../../../core/utils/view_state.dart';
import '../application/onboarding_flow_controller.dart';
import '../application/onboarding_providers.dart';

/// Screen 18 "Store Ready" (LAQOO_PHASE_2_UI_UX_DESIGN_BRIEF_v1.0.md SS10):
/// success indicator, store name, store URL, and both CTAs -- "Open My
/// Store" (primary) and "Go to Dashboard" (secondary). "Open My Store"
/// routes to the storefront placeholder shell (the full customer storefront
/// is Phase 3 scope, SS26) rather than a dead link, so the CTA path is real
/// even though the destination screen is not yet built.
class StoreReadyPage extends ConsumerWidget {
  const StoreReadyPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(onboardingSummaryProvider);
    final provisioning =
        ref.watch(onboardingFlowControllerProvider).provisioning;
    final domain = switch (provisioning) {
      ViewSuccess(:final data) => data.domain,
      _ => null,
    };

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(LaqooSpacing.xl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: summaryAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => Text('$error'),
                data: (result) => result.fold(
                  (summary) => _StoreReadyContent(
                    storeName: summary.store?.name,
                    domain: domain,
                  ),
                  (error) => Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(error.message, textAlign: TextAlign.center),
                      const SizedBox(height: LaqooSpacing.md),
                      LaqooButton(
                        label: 'Buka Dashboard',
                        onPressed: () =>
                            context.go(AppRoutes.dashboardOverview),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StoreReadyContent extends StatelessWidget {
  const _StoreReadyContent({this.storeName, this.domain});

  final String? storeName;
  final String? domain;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Icon(Icons.check_circle, size: 56, color: LaqooColors.success),
        const SizedBox(height: LaqooSpacing.md),
        const Text(
          'Toko Anda sudah siap!',
          style: LaqooTypography.heading1,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: LaqooSpacing.sm),
        if (storeName != null)
          Text(
            storeName!,
            style: LaqooTypography.heading3,
            textAlign: TextAlign.center,
          ),
        if (domain != null) ...[
          const SizedBox(height: LaqooSpacing.xxs),
          Text(
            domain!,
            style: LaqooTypography.bodySecondary,
            textAlign: TextAlign.center,
          ),
        ],
        const SizedBox(height: LaqooSpacing.xxl),
        LaqooButton(
          label: 'Buka Toko Saya',
          onPressed: () => context.go(AppRoutes.storefrontHome),
        ),
        const SizedBox(height: LaqooSpacing.md),
        OutlinedButton(
          onPressed: () => context.go(AppRoutes.dashboardOverview),
          child: const Text('Ke Dashboard'),
        ),
      ],
    );
  }
}
