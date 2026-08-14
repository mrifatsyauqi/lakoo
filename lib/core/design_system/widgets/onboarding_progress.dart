import 'package:flutter/material.dart';

import '../tokens/color_tokens.dart';
import '../tokens/spacing_tokens.dart';
import '../tokens/typography_tokens.dart';

/// Mobile step indicator (`● ○ ○ ○`), per
/// LAKOO_PHASE_2_UI_UX_DESIGN_BRIEF_v1.0.md SS3/SS17 ("ProgressDots").
class OnboardingProgressDots extends StatelessWidget {
  const OnboardingProgressDots({
    required this.currentStep,
    required this.totalSteps,
    super.key,
  });

  /// 1-based.
  final int currentStep;
  final int totalSteps;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Langkah $currentStep dari $totalSteps',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var step = 1; step <= totalSteps; step++)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: LakooSpacing.xxs),
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: step <= currentStep
                      ? LakooColors.primary
                      : LakooColors.border,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Desktop vertical step indicator, per
/// LAKOO_PHASE_2_UI_UX_DESIGN_BRIEF_v1.0.md SS14/SS17 ("OnboardingStepper").
class OnboardingStepper extends StatelessWidget {
  const OnboardingStepper({
    required this.currentStep,
    required this.labels,
    super.key,
  });

  /// 1-based.
  final int currentStep;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < labels.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: LakooSpacing.xs),
            child: _StepperRow(
              label: labels[i],
              state: switch (i + 1) {
                final s when s < currentStep => _StepState.done,
                final s when s == currentStep => _StepState.current,
                _ => _StepState.upcoming,
              },
            ),
          ),
      ],
    );
  }
}

enum _StepState { done, current, upcoming }

class _StepperRow extends StatelessWidget {
  const _StepperRow({required this.label, required this.state});

  final String label;
  final _StepState state;

  @override
  Widget build(BuildContext context) {
    final Widget marker = switch (state) {
      _StepState.done =>
        const Icon(Icons.check_circle, size: 18, color: LakooColors.success),
      _StepState.current => Container(
          width: 10,
          height: 10,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: LakooColors.primary,
          ),
        ),
      _StepState.upcoming => Container(
          width: 10,
          height: 10,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: LakooColors.border,
          ),
        ),
    };

    final textStyle = state == _StepState.upcoming
        ? LakooTypography.bodySecondary
        : LakooTypography.body;

    return Semantics(
      label: switch (state) {
        _StepState.done => '$label, selesai',
        _StepState.current => '$label, langkah saat ini',
        _StepState.upcoming => '$label, belum dimulai',
      },
      child: Row(
        children: [
          SizedBox(width: 18, height: 18, child: Center(child: marker)),
          const SizedBox(width: LakooSpacing.sm),
          Text(label, style: textStyle),
        ],
      ),
    );
  }
}
