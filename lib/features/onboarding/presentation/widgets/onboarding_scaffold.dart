import 'package:flutter/material.dart';

import '../../../../core/design_system/responsive/breakpoints.dart';
import '../../../../core/design_system/tokens/color_tokens.dart';
import '../../../../core/design_system/tokens/spacing_tokens.dart';
import '../../../../core/design_system/tokens/typography_tokens.dart';
import '../../../../core/design_system/widgets/onboarding_progress.dart';

/// Shared shell for the 4-step onboarding form flow (Create Store -> Choose
/// URL -> Choose Theme), per LAAQO_PHASE_2_UI_UX_DESIGN_BRIEF_v1.0.md SS5/6/7
/// (mobile mockups), SS14 (desktop two-column + stepper), and SS15
/// (responsive rules: wider tablet container, two-column desktop, no
/// blindly-stretched mobile layout). Centralizes the mobile/tablet/desktop
/// split so individual screens don't each re-implement breakpoint logic
/// (PROMPT_02B SS10).
class OnboardingScaffold extends StatelessWidget {
  const OnboardingScaffold({
    required this.title,
    required this.subtitle,
    required this.currentStep,
    required this.child,
    this.onBack,
    super.key,
  });

  final String title;
  final String subtitle;

  /// 1-based, out of [_stepLabels.length].
  final int currentStep;
  final Widget child;
  final VoidCallback? onBack;

  static const _stepLabels = ['Akun', 'Toko', 'URL', 'Tema'];

  @override
  Widget build(BuildContext context) {
    final isDesktop = context.isDesktop;
    final maxWidth = switch (context.screenSize) {
      ScreenSize.mobile => 480.0,
      ScreenSize.tablet => 600.0,
      ScreenSize.desktop => 480.0,
    };

    final formContent = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, style: LaaqoTypography.heading2),
          const SizedBox(height: LaaqoSpacing.xs),
          Text(subtitle, style: LaaqoTypography.bodySecondary),
          const SizedBox(height: LaaqoSpacing.xl),
          child,
          if (!isDesktop) ...[
            const SizedBox(height: LaaqoSpacing.xl),
            Center(
              child: OnboardingProgressDots(
                currentStep: currentStep,
                totalSteps: _stepLabels.length,
              ),
            ),
          ],
        ],
      ),
    );

    if (isDesktop) {
      return Scaffold(
        appBar: AppBar(
          leading: onBack != null ? BackButton(onPressed: onBack) : null,
          title: const Text('LAAQO'),
        ),
        body: Row(
          children: [
            Container(
              width: 280,
              padding: const EdgeInsets.all(LaaqoSpacing.xxl),
              color: LaaqoColors.surface,
              alignment: Alignment.topLeft,
              child: OnboardingStepper(
                currentStep: currentStep,
                labels: _stepLabels,
              ),
            ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(LaaqoSpacing.xxl),
                  child: formContent,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        leading: onBack != null ? BackButton(onPressed: onBack) : null,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(LaaqoSpacing.xl),
            child: formContent,
          ),
        ),
      ),
    );
  }
}
