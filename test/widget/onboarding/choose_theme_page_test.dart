import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laaqo/core/error/app_error.dart';
import 'package:laaqo/core/utils/view_state.dart';
import 'package:laaqo/features/onboarding/application/onboarding_flow_controller.dart';
import 'package:laaqo/features/onboarding/application/onboarding_form_state.dart';
import 'package:laaqo/features/onboarding/presentation/choose_theme_page.dart';
import 'package:laaqo/features/theme/domain/entities/theme_preset.dart';

import '../../helpers/viewport.dart';

const _presets = [
  ThemePreset(id: 'p-1', slug: 'minimal', name: 'Minimal', defaultConfig: {}),
  ThemePreset(id: 'p-2', slug: 'fashion', name: 'Fashion', defaultConfig: {}),
];

class _FixedStateController extends OnboardingFlowController {
  _FixedStateController(this._fixedState);

  final OnboardingFormState _fixedState;
  int loadCallCount = 0;
  String? lastSelectedSlug;

  @override
  OnboardingFormState build() => _fixedState;

  @override
  Future<void> loadThemePresets() async {
    loadCallCount++;
  }

  @override
  void selectTheme(String slug) {
    lastSelectedSlug = slug;
  }
}

void main() {
  testWidgets('should render every loaded theme preset', (tester) async {
    setTestViewportSize(tester, mobileViewport);
    final controller = _FixedStateController(const OnboardingFormState(
      idempotencyKey: 'k',
      themePresets: ViewState.success(_presets),
    ));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          onboardingFlowControllerProvider.overrideWith(() => controller),
        ],
        child: const MaterialApp(home: ChooseThemePage()),
      ),
    );

    expect(find.text('Minimal'), findsOneWidget);
    expect(find.text('Fashion'), findsOneWidget);
  });

  testWidgets(
      'should mark the selected preset and disable continue until one is chosen',
      (tester) async {
    setTestViewportSize(tester, mobileViewport);
    final controller = _FixedStateController(const OnboardingFormState(
      idempotencyKey: 'k',
      themePresets: ViewState.success(_presets),
    ));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          onboardingFlowControllerProvider.overrideWith(() => controller),
        ],
        child: const MaterialApp(home: ChooseThemePage()),
      ),
    );

    final continueButton =
        tester.widget<ElevatedButton>(find.byType(ElevatedButton));
    expect(continueButton.onPressed, isNull);

    await tester.tap(find.text('Fashion'));
    await tester.pump();

    expect(controller.lastSelectedSlug, 'fashion');
  });

  testWidgets('should show the loading state while presets are being fetched',
      (tester) async {
    setTestViewportSize(tester, mobileViewport);
    final controller = _FixedStateController(const OnboardingFormState(
      idempotencyKey: 'k',
      themePresets: ViewState.loading(),
    ));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          onboardingFlowControllerProvider.overrideWith(() => controller),
        ],
        child: const MaterialApp(home: ChooseThemePage()),
      ),
    );
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('should show a retry action when loading presets fails',
      (tester) async {
    setTestViewportSize(tester, mobileViewport);
    final controller = _FixedStateController(const OnboardingFormState(
      idempotencyKey: 'k',
      themePresets: ViewState.error(NetworkError('Gagal memuat tema.')),
    ));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          onboardingFlowControllerProvider.overrideWith(() => controller),
        ],
        child: const MaterialApp(home: ChooseThemePage()),
      ),
    );

    expect(find.text('Gagal memuat tema.'), findsOneWidget);
    await tester.tap(find.text('Coba lagi'));
    await tester.pump();

    expect(controller.loadCallCount, greaterThanOrEqualTo(1));
  });
}
