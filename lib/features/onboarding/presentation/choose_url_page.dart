import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/configuration/app_config_provider.dart';
import '../../../app/router/app_router.dart';
import '../../../core/design_system/tokens/color_tokens.dart';
import '../../../core/design_system/tokens/spacing_tokens.dart';
import '../../../core/design_system/tokens/typography_tokens.dart';
import '../../../core/design_system/widgets/laqoo_button.dart';
import '../application/onboarding_flow_controller.dart';
import '../application/onboarding_form_state.dart';
import 'widgets/onboarding_scaffold.dart';

/// Screens 09-13 "Choose Store URL" / "Subdomain Checking" / "Available" /
/// "Taken" / "Error" (LAQOO_PHASE_2_UI_UX_DESIGN_BRIEF_v1.0.md SS6) as one
/// screen with state variants, matching the brief's own layout: the full
/// domain preview and availability line render below the input field, not
/// inside it.
class ChooseUrlPage extends ConsumerStatefulWidget {
  const ChooseUrlPage({super.key});

  @override
  ConsumerState<ChooseUrlPage> createState() => _ChooseUrlPageState();
}

class _ChooseUrlPageState extends ConsumerState<ChooseUrlPage> {
  late final TextEditingController _controller;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
        text: ref.read(onboardingFlowControllerProvider).subdomain);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    ref.read(onboardingFlowControllerProvider.notifier).setSubdomain(value);
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      ref
          .read(onboardingFlowControllerProvider.notifier)
          .checkSubdomainAvailability();
    });
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(onboardingFlowControllerProvider);
    final platformDomain = ref.watch(appConfigProvider).platformStoreDomain;
    final fullDomain = '${formState.subdomain}.$platformDomain';

    return OnboardingScaffold(
      title: 'Pilih URL toko Anda',
      subtitle: 'Pelanggan akan mengunjungi toko Anda di alamat ini.',
      currentStep: 3,
      onBack: () => context.go(AppRoutes.onboardingCreateStore),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _controller,
            onChanged: _onChanged,
            decoration: const InputDecoration(
              labelText: 'URL Toko',
              hintText: 'budifashion',
            ),
          ),
          const SizedBox(height: LaqooSpacing.sm),
          if (formState.subdomain.isNotEmpty)
            Text(fullDomain, style: LaqooTypography.bodySecondary),
          const SizedBox(height: LaqooSpacing.xs),
          _AvailabilityStatus(
            formState: formState,
            onRetry: () => ref
                .read(onboardingFlowControllerProvider.notifier)
                .checkSubdomainAvailability(),
          ),
          const SizedBox(height: LaqooSpacing.xl),
          LaqooButton(
            label: 'Lanjutkan',
            onPressed: formState.canContinueFromUrlStep
                ? () => context.go(AppRoutes.onboardingChooseTheme)
                : null,
          ),
        ],
      ),
    );
  }
}

class _AvailabilityStatus extends StatelessWidget {
  const _AvailabilityStatus({required this.formState, required this.onRetry});

  final OnboardingFormState formState;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return switch (formState.subdomainAvailability) {
      SubdomainAvailability.idle => const SizedBox.shrink(),
      SubdomainAvailability.checking => const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: LaqooSpacing.xs),
            Text('Memeriksa ketersediaan...',
                style: LaqooTypography.bodySecondary),
          ],
        ),
      SubdomainAvailability.available => const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle, size: 18, color: LaqooColors.success),
            SizedBox(width: LaqooSpacing.xs),
            Text('Tersedia', style: TextStyle(color: LaqooColors.success)),
          ],
        ),
      SubdomainAvailability.taken => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cancel, size: 18, color: LaqooColors.error),
            const SizedBox(width: LaqooSpacing.xs),
            Flexible(
              child: Text(
                formState.subdomainMessage ??
                    'URL ini sudah digunakan toko lain.',
                style: const TextStyle(color: LaqooColors.error),
              ),
            ),
          ],
        ),
      SubdomainAvailability.invalid => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cancel, size: 18, color: LaqooColors.error),
            const SizedBox(width: LaqooSpacing.xs),
            Flexible(
              child: Text(
                formState.subdomainMessage ?? 'URL ini tidak tersedia.',
                style: const TextStyle(color: LaqooColors.error),
              ),
            ),
          ],
        ),
      SubdomainAvailability.error => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Flexible(
              child: Text('Tidak dapat memeriksa ketersediaan.',
                  style: LaqooTypography.bodySecondary),
            ),
            const SizedBox(width: LaqooSpacing.xs),
            TextButton(onPressed: onRetry, child: const Text('Coba Lagi')),
          ],
        ),
    };
  }
}
