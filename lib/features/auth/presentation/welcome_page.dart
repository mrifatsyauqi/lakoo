import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../core/design_system/tokens/spacing_tokens.dart';
import '../../../core/design_system/tokens/typography_tokens.dart';
import '../../../core/design_system/widgets/lakoo_button.dart';

/// Screen 01 "Welcome" (PROMPT_02 SS18) -- the merchant app's entry point
/// before authentication.
class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(LakooSpacing.xl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Lakoo', style: LakooTypography.heading1),
                  const SizedBox(height: LakooSpacing.xs),
                  const Text(
                    'Buka dan kelola toko fashion Anda sendiri.',
                    style: LakooTypography.bodySecondary,
                  ),
                  const SizedBox(height: LakooSpacing.xxl),
                  LakooButton(
                    label: 'Masuk',
                    onPressed: () => context.go(AppRoutes.login),
                  ),
                  const SizedBox(height: LakooSpacing.md),
                  OutlinedButton(
                    onPressed: () => context.go(AppRoutes.register),
                    child: const Text('Daftar Toko Baru'),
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
