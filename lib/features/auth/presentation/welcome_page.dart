import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../core/design_system/responsive/breakpoints.dart';
import '../../../core/design_system/tokens/spacing_tokens.dart';
import '../../../core/design_system/tokens/typography_tokens.dart';
import '../../../core/design_system/widgets/laqoo_button.dart';

/// Screen 01 "Welcome" (LAQOO_PHASE_2_UI_UX_DESIGN_BRIEF_v1.0.md SS4/SS22)
/// -- the merchant app's entry point before authentication. A single
/// primary CTA ("Get Started") starts the new-merchant flow
/// (Welcome -> Register, brief SS23); the secondary link is for returning
/// merchants.
class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final maxWidth = context.isMobile ? 400.0 : 440.0;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(LaqooSpacing.xl),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('LAQOO', style: LaqooTypography.heading1),
                  const SizedBox(height: LaqooSpacing.xs),
                  const Text(
                    'Mulai jualan online bersama Laqoo.',
                    style: LaqooTypography.bodySecondary,
                  ),
                  const SizedBox(height: LaqooSpacing.xxl),
                  LaqooButton(
                    label: 'Mulai',
                    onPressed: () => context.go(AppRoutes.register),
                  ),
                  const SizedBox(height: LaqooSpacing.md),
                  Center(
                    child: TextButton(
                      onPressed: () => context.go(AppRoutes.login),
                      child: const Text('Sudah punya akun? Masuk'),
                    ),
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
