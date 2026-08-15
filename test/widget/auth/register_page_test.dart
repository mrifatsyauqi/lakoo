import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:laaqo/app/router/app_router.dart';
import 'package:laaqo/core/error/app_error.dart';
import 'package:laaqo/core/utils/view_state.dart';
import 'package:laaqo/features/auth/application/register_controller.dart';
import 'package:laaqo/features/auth/domain/auth_user.dart';
import 'package:laaqo/features/auth/domain/registration_outcome.dart';
import 'package:laaqo/features/auth/presentation/register_page.dart';
import 'package:laaqo/features/auth/presentation/verify_email_page.dart';

const _outcome = RegistrationOutcome(
  user: AuthUser(id: 'user-1', email: 'budi@example.com'),
  emailConfirmationRequired: true,
);

class _FixedRegisterController extends RegisterController {
  _FixedRegisterController({this.outcome, this.error});

  final RegistrationOutcome? outcome;
  final ValidationError? error;

  @override
  ViewState<RegistrationOutcome> build() => const ViewState.initial();

  @override
  Future<void> submit({
    required String email,
    required String password,
    required String fullName,
  }) async {
    state =
        error != null ? ViewState.error(error!) : ViewState.success(outcome!);
  }
}

GoRouter _buildRouter() {
  return GoRouter(
    initialLocation: AppRoutes.register,
    routes: [
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterPage(),
      ),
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
    ],
  );
}

Future<void> _fillAndSubmit(WidgetTester tester) async {
  await tester.enterText(find.byType(TextFormField).at(0), 'Budi Santoso');
  await tester.enterText(find.byType(TextFormField).at(1), 'budi@example.com');
  await tester.enterText(find.byType(TextFormField).at(2), 'password123');
  await tester.enterText(find.byType(TextFormField).at(3), 'password123');
  await tester.tap(find.text('Daftar'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
      'should navigate to VerifyEmailPage when registration succeeds without a session',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          registerControllerProvider
              .overrideWith(() => _FixedRegisterController(outcome: _outcome)),
        ],
        child: MaterialApp.router(routerConfig: _buildRouter()),
      ),
    );
    await tester.pumpAndSettle();

    await _fillAndSubmit(tester);

    expect(find.byType(VerifyEmailPage), findsOneWidget);
    expect(find.text('budi@example.com'), findsOneWidget);
  });

  testWidgets(
      'should not navigate manually when registration succeeds with a session '
      '(session-driven router redirect owns that transition)', (tester) async {
    const sessionOutcome = RegistrationOutcome(
      user: AuthUser(id: 'user-1', email: 'budi@example.com'),
      emailConfirmationRequired: false,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          registerControllerProvider.overrideWith(
              () => _FixedRegisterController(outcome: sessionOutcome)),
        ],
        child: MaterialApp.router(routerConfig: _buildRouter()),
      ),
    );
    await tester.pumpAndSettle();

    await _fillAndSubmit(tester);

    expect(find.byType(VerifyEmailPage), findsNothing);
    expect(find.byType(RegisterPage), findsOneWidget);
  });

  testWidgets('should show the existing error snackbar on registration failure',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          registerControllerProvider.overrideWith(() =>
              _FixedRegisterController(
                  error: const ValidationError('Email sudah terdaftar.'))),
        ],
        child: MaterialApp.router(routerConfig: _buildRouter()),
      ),
    );
    await tester.pumpAndSettle();

    await _fillAndSubmit(tester);

    expect(find.text('Email sudah terdaftar.'), findsOneWidget);
  });
}
