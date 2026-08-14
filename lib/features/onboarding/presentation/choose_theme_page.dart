import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../core/design_system/tokens/radius_tokens.dart';
import '../../../core/design_system/tokens/spacing_tokens.dart';
import '../../../core/design_system/tokens/typography_tokens.dart';
import '../../../core/design_system/widgets/async_view.dart';
import '../../../core/design_system/widgets/lakoo_button.dart';
import '../../theme/domain/entities/theme_preset.dart';
import '../application/onboarding_flow_controller.dart';

/// Screens 14-15 "Choose Theme" / "Theme Preview" (PROMPT_02 SS18) as one
/// screen: selecting a preset shows its preview inline, per SS18's
/// state/variant guidance. Full customizer/live rendering is out of Phase 2
/// scope (PROMPT_02 SS22) -- this only lists platform-provisioned presets
/// (`theme_presets`, never a hardcoded UUID) and lets the merchant pick one.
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

    return Scaffold(
      appBar: AppBar(title: const Text('Pilih Tema Awal')),
      body: SafeArea(
        child: AsyncView<List<ThemePreset>>(
          state: formState.themePresets,
          onRetry: controller.loadThemePresets,
          builder: (context, presets) {
            return Padding(
              padding: const EdgeInsets.all(LakooSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Pilih tampilan awal toko Anda',
                      style: LakooTypography.heading2),
                  const SizedBox(height: LakooSpacing.xs),
                  const Text(
                    'Anda dapat menyesuaikannya lebih lanjut nanti.',
                    style: LakooTypography.bodySecondary,
                  ),
                  const SizedBox(height: LakooSpacing.xl),
                  Expanded(
                    child: GridView.builder(
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 220,
                        mainAxisSpacing: LakooSpacing.md,
                        crossAxisSpacing: LakooSpacing.md,
                        childAspectRatio: 0.8,
                      ),
                      itemCount: presets.length,
                      itemBuilder: (context, index) {
                        final preset = presets[index];
                        final isSelected =
                            preset.slug == formState.selectedThemeSlug;
                        return _ThemePresetCard(
                          preset: preset,
                          isSelected: isSelected,
                          onTap: () => controller.selectTheme(preset.slug),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: LakooSpacing.xl),
                  LakooButton(
                    label: 'Buat Toko',
                    onPressed: formState.selectedThemeSlug == null
                        ? null
                        : () => context.go(AppRoutes.onboardingProvisioning),
                  ),
                ],
              ),
            );
          },
        ),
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
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(LakooRadius.md),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(LakooRadius.md),
          border: Border.all(
            color: isSelected
                ? Theme.of(context).colorScheme.primary
                : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
        ),
        padding: const EdgeInsets.all(LakooSpacing.md),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.palette_outlined,
                size: 40,
                color: isSelected
                    ? Theme.of(context).colorScheme.primary
                    : Colors.grey),
            const SizedBox(height: LakooSpacing.sm),
            Text(preset.name, style: LakooTypography.body),
          ],
        ),
      ),
    );
  }
}
