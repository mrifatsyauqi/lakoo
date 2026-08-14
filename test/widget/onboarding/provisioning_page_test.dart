import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lakoo/core/error/app_error.dart';
import 'package:lakoo/core/utils/view_state.dart';
import 'package:lakoo/features/onboarding/application/onboarding_flow_controller.dart';
import 'package:lakoo/features/onboarding/application/onboarding_form_state.dart';
import 'package:lakoo/features/onboarding/domain/entities/onboarding_result.dart';
import 'package:lakoo/features/onboarding/presentation/provisioning_page.dart';

class _RetryTrackingController extends OnboardingFlowController {
  int provisionCallCount = 0;

  @override
  OnboardingFormState build() {
    return const OnboardingFormState(
      idempotencyKey: 'k',
      provisioning:
          ViewState<OnboardingResult>.error(NetworkError('Gagal terhubung.')),
    );
  }

  @override
  Future<void> provision() async {
    provisionCallCount++;
  }
}

void main() {
  testWidgets(
      'ProvisioningPage should show the error message and retry when the '
      'controller is in an error state', (tester) async {
    final controller = _RetryTrackingController();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          onboardingFlowControllerProvider.overrideWith(() => controller),
        ],
        child: const MaterialApp(home: ProvisioningPage()),
      ),
    );
    await tester.pump();

    expect(find.text('Kami belum bisa menyiapkan toko Anda'), findsOneWidget);
    expect(find.text('Gagal terhubung.'), findsOneWidget);

    // initState already triggers one provision() call.
    expect(controller.provisionCallCount, 1);

    await tester.tap(find.text('Coba Lagi'));
    await tester.pump();

    expect(controller.provisionCallCount, 2);
  });
}
