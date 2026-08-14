import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laqoo/app/configuration/app_config.dart';
import 'package:laqoo/app/configuration/app_config_provider.dart';
import 'package:laqoo/app/configuration/environment.dart';
import 'package:laqoo/core/utils/view_state.dart';
import 'package:laqoo/features/auth/presentation/welcome_page.dart';
import 'package:laqoo/features/onboarding/application/onboarding_flow_controller.dart';
import 'package:laqoo/features/onboarding/application/onboarding_form_state.dart';
import 'package:laqoo/features/onboarding/presentation/choose_theme_page.dart';
import 'package:laqoo/features/onboarding/presentation/choose_url_page.dart';
import 'package:laqoo/features/theme/domain/entities/theme_preset.dart';

import '../helpers/viewport.dart';

const _testConfig = AppConfig(
  environment: Environment.development,
  apiBaseUrl: 'http://localhost:8080/api/v1',
  supabaseUrl: 'https://test.supabase.co',
  supabaseAnonKey: 'test-anon-key',
  platformStoreDomain: 'laaqo.com',
);

const _presets = [
  ThemePreset(id: 'p-1', slug: 'minimal', name: 'Minimal', defaultConfig: {}),
];

/// PROMPT_02B SS24/SS28: verifies each reference viewport
/// (390x844 mobile, 768x1024 tablet, 1440x900 desktop) renders each screen
/// without a layout exception (overflow, unbounded constraints, etc.).
/// This is a structural check, not pixel-level visual verification -- see
/// the Phase 2B report's "Visual Verification Method" for that limitation.
void main() {
  for (final entry in {
    'mobile': mobileViewport,
    'tablet': tabletViewport,
    'desktop': desktopViewport,
  }.entries) {
    testWidgets('WelcomePage should not overflow on ${entry.key}',
        (tester) async {
      setTestViewportSize(tester, entry.value);
      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: WelcomePage())),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('ChooseUrlPage should not overflow on ${entry.key}',
        (tester) async {
      setTestViewportSize(tester, entry.value);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [appConfigProvider.overrideWithValue(_testConfig)],
          child: const MaterialApp(home: ChooseUrlPage()),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('ChooseThemePage should not overflow on ${entry.key}',
        (tester) async {
      setTestViewportSize(tester, entry.value);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            onboardingFlowControllerProvider
                .overrideWith(_FixedThemeController.new),
          ],
          child: const MaterialApp(home: ChooseThemePage()),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}

class _FixedThemeController extends OnboardingFlowController {
  @override
  OnboardingFormState build() => const OnboardingFormState(
        idempotencyKey: 'k',
        themePresets: ViewState.success(_presets),
        selectedThemeSlug: 'minimal',
      );

  @override
  Future<void> loadThemePresets() async {}
}
