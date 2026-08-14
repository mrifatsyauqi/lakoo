import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lakoo/app/configuration/app_config.dart';
import 'package:lakoo/app/configuration/app_config_provider.dart';
import 'package:lakoo/app/configuration/environment.dart';
import 'package:lakoo/features/onboarding/application/onboarding_flow_controller.dart';
import 'package:lakoo/features/onboarding/application/onboarding_form_state.dart';
import 'package:lakoo/features/onboarding/presentation/choose_url_page.dart';

import '../../helpers/viewport.dart';

const _testConfig = AppConfig(
  environment: Environment.development,
  apiBaseUrl: 'http://localhost:8080/api/v1',
  supabaseUrl: 'https://test.supabase.co',
  supabaseAnonKey: 'test-anon-key',
  platformStoreDomain: 'lakoo.app',
);

class _FixedStateController extends OnboardingFlowController {
  _FixedStateController(this._fixedState);

  final OnboardingFormState _fixedState;

  @override
  OnboardingFormState build() => _fixedState;

  @override
  Future<void> checkSubdomainAvailability() async {}
}

Widget _pumpWith(OnboardingFormState state) {
  return ProviderScope(
    overrides: [
      appConfigProvider.overrideWithValue(_testConfig),
      onboardingFlowControllerProvider
          .overrideWith(() => _FixedStateController(state)),
    ],
    child: const MaterialApp(home: ChooseUrlPage()),
  );
}

void main() {
  testWidgets(
      'should show a check icon, "Tersedia", and enabled continue button',
      (tester) async {
    const state = OnboardingFormState(
      idempotencyKey: 'k',
      subdomain: 'budi-fashion',
      subdomainAvailability: SubdomainAvailability.available,
    );

    await tester.pumpWidget(_pumpWith(state));

    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(find.text('Tersedia'), findsOneWidget);
    expect(find.text('budi-fashion.lakoo.app'), findsOneWidget);
    final button = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
    expect(button.onPressed, isNotNull);
  });

  testWidgets(
      'should show a cancel icon and a taken message, with continue disabled',
      (tester) async {
    const state = OnboardingFormState(
      idempotencyKey: 'k',
      subdomain: 'budi-fashion',
      subdomainAvailability: SubdomainAvailability.taken,
      subdomainMessage: 'URL ini sudah digunakan toko lain.',
    );

    await tester.pumpWidget(_pumpWith(state));

    expect(find.byIcon(Icons.cancel), findsOneWidget);
    expect(find.text('URL ini sudah digunakan toko lain.'), findsOneWidget);
    final button = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
    expect(button.onPressed, isNull);
  });

  testWidgets('should show a checking spinner while availability is in flight',
      (tester) async {
    const state = OnboardingFormState(
      idempotencyKey: 'k',
      subdomain: 'budi-fashion',
      subdomainAvailability: SubdomainAvailability.checking,
    );

    await tester.pumpWidget(_pumpWith(state));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Memeriksa ketersediaan...'), findsOneWidget);
  });

  testWidgets('should show a retry action on a network error', (tester) async {
    const state = OnboardingFormState(
      idempotencyKey: 'k',
      subdomain: 'budi-fashion',
      subdomainAvailability: SubdomainAvailability.error,
    );

    await tester.pumpWidget(_pumpWith(state));

    expect(find.text('Tidak dapat memeriksa ketersediaan.'), findsOneWidget);
    expect(find.text('Coba Lagi'), findsOneWidget);
  });

  testWidgets('long subdomain values should not overflow the layout',
      (tester) async {
    setTestViewportSize(tester, mobileViewport);

    const state = OnboardingFormState(
      idempotencyKey: 'k',
      subdomain: 'toko-fashion-terlengkap-dan-terpercaya-se-indonesia',
      subdomainAvailability: SubdomainAvailability.available,
    );

    await tester.pumpWidget(_pumpWith(state));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
