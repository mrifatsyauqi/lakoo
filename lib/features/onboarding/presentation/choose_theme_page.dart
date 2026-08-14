import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../core/design_system/responsive/breakpoints.dart';
import '../../../core/design_system/tokens/color_tokens.dart';
import '../../../core/design_system/tokens/radius_tokens.dart';
import '../../../core/design_system/tokens/spacing_tokens.dart';
import '../../../core/design_system/tokens/typography_tokens.dart';
import '../../../core/design_system/widgets/async_view.dart';
import '../../../core/design_system/widgets/lakoo_button.dart';
import '../../theme/domain/entities/theme_preset.dart';
import '../application/onboarding_flow_controller.dart';
import 'widgets/onboarding_scaffold.dart';

/// Screens 14-15 "Choose Theme" / "Theme Preview"
/// (LAKOO_PHASE_2_UI_UX_DESIGN_BRIEF_v1.0.md SS7) as one screen: selecting
/// a preset shows its selected state inline, per the brief's own
/// state/variant guidance. Full customizer/live rendering is out of Phase 2
/// scope (SS7 "Full visual customization belongs to Phase 3") -- this only
/// lists platform-provisioned presets (`theme_presets`, never a hardcoded
/// UUID) and lets the merchant pick one.
class ChooseThemePage extends ConsumerStatefulWidget {
  const ChooseThemePage({super.key});

  @override
  ConsumerState<ChooseThemePage> createState() => _ChooseThemePageState();
}

class _ChooseThemePageState extends ConsumerState<ChooseThemePage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() =>
        ref.read(onboardingFlowControllerProvider.notifier).loadThemePresets());
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(onboardingFlowControllerProvider);
    final controller = ref.read(onboardingFlowControllerProvider.notifier);

    // Wider grid on tablet/desktop (brief SS8/SS9: "Larger theme preview
    // grid" / "Larger preview cards") rather than a stretched mobile grid.
    final maxCrossAxisExtent = switch (context.screenSize) {
      ScreenSize.mobile => 220.0,
      ScreenSize.tablet => 260.0,
      ScreenSize.desktop => 280.0,
    };

    return OnboardingScaffold(
      title: 'Pilih tampilan awal toko Anda',
      subtitle: 'Anda dapat menyesuaikannya lebih lanjut nanti.',
      currentStep: 4,
      onBack: () => context.go(AppRoutes.onboardingChooseUrl),
      child: AsyncView<List<ThemePreset>>(
        state: formState.themePresets,
        onRetry: controller.loadThemePresets,
        builder: (context, presets) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: maxCrossAxisExtent,
                  mainAxisSpacing: LakooSpacing.md,
                  crossAxisSpacing: LakooSpacing.md,
                  childAspectRatio: 0.8,
                ),
                itemCount: presets.length,
                itemBuilder: (context, index) {
                  final preset = presets[index];
                  final isSelected = preset.slug == formState.selectedThemeSlug;
                  return _ThemePresetCard(
                    preset: preset,
                    isSelected: isSelected,
                    onTap: () => controller.selectTheme(preset.slug),
                  );
                },
              ),
              const SizedBox(height: LakooSpacing.xl),
              LakooButton(
                label: 'Lanjutkan',
                onPressed: formState.selectedThemeSlug == null
                    ? null
                    : () => context.go(AppRoutes.onboardingProvisioning),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ThemePresetCard extends StatelessWidget {
  const _ThemePresetCard({
    required this.preset,
    required this.isSelected,
    required this.onTap,
  });

  final ThemePreset preset;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      label: preset.name,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(LakooRadius.md),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(LakooRadius.md),
            color: LakooColors.surface,
            border: Border.all(
              color: isSelected ? LakooColors.primary : LakooColors.border,
              width: isSelected ? 2 : 1,
            ),
          ),
          padding: const EdgeInsets.all(LakooSpacing.md),
          child: Stack(
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.palette_outlined,
                    size: 40,
                    color: isSelected
                        ? LakooColors.primary
                        : LakooColors.textSecondary,
                  ),
                  const SizedBox(height: LakooSpacing.sm),
                  Text(preset.name, style: LakooTypography.body),
                ],
              ),
              if (isSelected)
                const Positioned(
                  top: 0,
                  right: 0,
                  child: Icon(Icons.check_circle,
                      size: 20, color: LakooColors.primary),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
