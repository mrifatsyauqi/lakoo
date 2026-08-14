import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../core/design_system/tokens/color_tokens.dart';
import '../../../core/design_system/tokens/spacing_tokens.dart';
import '../../../core/design_system/tokens/typography_tokens.dart';
import '../../../core/design_system/widgets/laaqo_button.dart';
import '../../../core/utils/view_state.dart';
import '../application/onboarding_flow_controller.dart';

/// Screens 16-17 "Creating Store" / "Provisioning Error"
/// (LAAQO_PHASE_2_UI_UX_DESIGN_BRIEF_v1.0.md SS8/SS9) as one screen with
/// state variants. Retries reuse the same `idempotencyKey` held in
/// [OnboardingFormState], so a retry after a network failure cannot create
/// duplicate tenant/store rows (DATABASE_SCHEMA_LAAQO_v2.0.md SS52).
class ProvisioningPage extends ConsumerStatefulWidget {
  const ProvisioningPage({super.key});

  @override
  ConsumerState<ProvisioningPage> createState() => _ProvisioningPageState();
}

class _ProvisioningPageState extends ConsumerState<ProvisioningPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(_provision);
  }

  void _provision() {
    ref.read(onboardingFlowControllerProvider.notifier).provision();
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(onboardingFlowControllerProvider);

    ref.listen(onboardingFlowControllerProvider, (previous, next) {
      if (next.provisioning is ViewSuccess) {
        context.go(AppRoutes.onboardingStoreReady);
      }
    });

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(LaaqoSpacing.xl),
            child: switch (formState.provisioning) {
              ViewError(:final error) => Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline,
                        size: 48, color: LaaqoColors.error),
                    const SizedBox(height: LaaqoSpacing.md),
                    const Text('Kami belum bisa menyiapkan toko Anda',
                        style: LaaqoTypography.heading2,
                        textAlign: TextAlign.center),
                    const SizedBox(height: LaaqoSpacing.xs),
                    Text(error.message,
                        style: LaaqoTypography.bodySecondary,
                        textAlign: TextAlign.center),
                    const SizedBox(height: LaaqoSpacing.xs),
                    const Text('Akun Anda aman.',
                        style: LaaqoTypography.caption,
                        textAlign: TextAlign.center),
                    const SizedBox(height: LaaqoSpacing.xl),
                    LaaqoButton(label: 'Coba Lagi', onPressed: _provision),
                    const SizedBox(height: LaaqoSpacing.md),
                    TextButton(
                      onPressed: () =>
                          context.go(AppRoutes.onboardingCreateStore),
                      child: const Text('Kembali ke Pengaturan Toko'),
                    ),
                  ],
                ),
              _ => const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: LaaqoSpacing.xl),
                    Text('Menyiapkan toko Anda...',
                        style: LaaqoTypography.heading3),
                  ],
                ),
            },
          ),
        ),
      ),
    );
  }
}
