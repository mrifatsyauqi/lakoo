import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/configuration/app_config_provider.dart';
import '../../../app/router/app_router.dart';
import '../../../core/design_system/tokens/spacing_tokens.dart';
import '../../../core/design_system/tokens/typography_tokens.dart';
import '../../../core/design_system/widgets/lakoo_button.dart';
import '../application/onboarding_flow_controller.dart';
import '../application/onboarding_form_state.dart';

/// Screens 09-13 "Choose Store URL" / "Subdomain Checking" / "Available" /
/// "Taken" / "Error" (PROMPT_02 SS18) as one screen with state variants,
/// per PROMPT_02 SS18's own guidance to prefer state/variant patterns over
/// duplicate routes for what is fundamentally one field's validation states.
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

    return Scaffold(
      appBar: AppBar(title: const Text('Pilih URL Toko')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(LakooSpacing.xl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('URL toko Anda', style: LakooTypography.heading2),
                  const SizedBox(height: LakooSpacing.xs),
                  const Text(
                    'Pelanggan akan mengunjungi toko Anda di alamat ini.',
                    style: LakooTypography.bodySecondary,
                  ),
                  const SizedBox(height: LakooSpacing.xl),
                  TextField(
                    controller: _controller,
                    onChanged: _onChanged,
                    decoration: InputDecoration(
                      labelText: 'URL Toko',
                      suffixText: '.$platformDomain',
                      helperText: formState.subdomainMessage,
                      helperMaxLines: 2,
                      suffixIcon: _StatusIcon(formState.subdomainAvailability),
                    ),
                  ),
                  const SizedBox(height: LakooSpacing.xl),
                  LakooButton(
                    label: 'Lanjutkan',
                    onPressed: formState.canContinueFromUrlStep
                        ? () => context.go(AppRoutes.onboardingChooseTheme)
                        : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusIcon extends StatelessWidget {
  const _StatusIcon(this.availability);

  final SubdomainAvailability availability;

  @override
  Widget build(BuildContext context) {
    return switch (availability) {
      SubdomainAvailability.idle => const SizedBox.shrink(),
      SubdomainAvailability.checking => const Padding(
          padding: EdgeInsets.all(LakooSpacing.sm),
          child: SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      SubdomainAvailability.available =>
        const Icon(Icons.check_circle, color: Colors.green),
      SubdomainAvailability.taken ||
      SubdomainAvailability.invalid ||
      SubdomainAvailability.error =>
        const Icon(Icons.error, color: Colors.red),
    };
  }
}
