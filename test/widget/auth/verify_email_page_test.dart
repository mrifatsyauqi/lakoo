import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:laaqo/app/router/app_router.dart';
import 'package:laaqo/core/error/app_error.dart';
import 'package:laaqo/core/utils/view_state.dart';
import 'package:laaqo/features/auth/application/verify_email_controller.dart';
import 'package:laaqo/features/auth/presentation/verify_email_page.dart';

enum _ResendOutcome { success, networkError, rateLimited }

class _FixedVerifyEmailController extends VerifyEmailController {
  _FixedVerifyEmailController({bool asError = false})
      : outcome =
            asError ? _ResendOutcome.networkError : _ResendOutcome.success;

  _FixedVerifyEmailController.withOutcome(this.outcome);

  final _ResendOutcome outcome;
  int callCount = 0;

  @override
  ViewState<void> build() => const ViewState.initial();

  @override
  Future<void> resend(String email) async {
    callCount++;
    state = switch (outcome) {
      _ResendOutcome.success => const ViewState.success(null),
      _ResendOutcome.networkError => const ViewState.error(
          NetworkError('Tidak dapat mengirim ulang email. Silakan coba lagi.')),
      _ResendOutcome.rateLimited => const ViewState.error(RateLimitError(
          'Terlalu banyak permintaan. Silakan tunggu beberapa saat '
          'sebelum meminta email baru.')),
    };
  }
}

GoRouter _buildRouter() {
  return GoRouter(
    initialLocation: '${AppRoutes.verifyEmail}?email=budi@example.com',
    routes: [
      GoRoute(
        path: AppRoutes.verifyEmail,
        builder: (context, state) => VerifyEmailPage(
          email: state.uri.queryParameters['email'] ?? '',
        ),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) =>
            const Scaffold(body: Text('Login placeholder')),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) =>
            const Scaffold(body: Text('Register placeholder')),
      ),
    ],
  );
}

void main() {
  testWidgets('should show the email address that was just registered',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          verifyEmailControllerProvider
              .overrideWith(_FixedVerifyEmailController.new),
        ],
        child: MaterialApp.router(routerConfig: _buildRouter()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Periksa Email Anda'), findsOneWidget);
    expect(find.text('budi@example.com'), findsOneWidget);
  });

  testWidgets('resend should show a success snackbar', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          verifyEmailControllerProvider
              .overrideWith(_FixedVerifyEmailController.new),
        ],
        child: MaterialApp.router(routerConfig: _buildRouter()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Kirim Ulang Email'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Email verifikasi telah dikirim ulang.'), findsOneWidget);

    // Dispose the cooldown Timer started by the tap above before the test
    // ends, instead of waiting out the real 30s cooldown.
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('resend should show a failure snackbar', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          verifyEmailControllerProvider
              .overrideWith(() => _FixedVerifyEmailController(asError: true)),
        ],
        child: MaterialApp.router(routerConfig: _buildRouter()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Kirim Ulang Email'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Tidak dapat mengirim ulang email. Silakan coba lagi.'),
        findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('resend rate-limit should show the specific rate-limit message',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          verifyEmailControllerProvider.overrideWith(() =>
              _FixedVerifyEmailController.withOutcome(
                  _ResendOutcome.rateLimited)),
        ],
        child: MaterialApp.router(routerConfig: _buildRouter()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Kirim Ulang Email'));
    await tester.pump();
    await tester.pump();

    expect(
        find.text('Terlalu banyak permintaan. Silakan tunggu beberapa saat '
            'sebelum meminta email baru.'),
        findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
      'resend should be disabled during cooldown so it cannot be spammed',
      (tester) async {
    final controller = _FixedVerifyEmailController();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          verifyEmailControllerProvider.overrideWith(() => controller),
        ],
        child: MaterialApp.router(routerConfig: _buildRouter()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Kirim Ulang Email'));
    await tester.pump();
    await tester.pump();

    expect(controller.callCount, 1);

    final button = tester.widget<OutlinedButton>(find.byType(OutlinedButton));
    expect(button.onPressed, isNull);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('"Sudah Verifikasi? Masuk" should navigate to login',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          verifyEmailControllerProvider
              .overrideWith(_FixedVerifyEmailController.new),
        ],
        child: MaterialApp.router(routerConfig: _buildRouter()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sudah Verifikasi? Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('Login placeholder'), findsOneWidget);
  });

  testWidgets('"Kembali ke Daftar" should navigate back to register',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          verifyEmailControllerProvider
              .overrideWith(_FixedVerifyEmailController.new),
        ],
        child: MaterialApp.router(routerConfig: _buildRouter()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Kembali ke Daftar'));
    await tester.pumpAndSettle();

    expect(find.text('Register placeholder'), findsOneWidget);
  });
}
