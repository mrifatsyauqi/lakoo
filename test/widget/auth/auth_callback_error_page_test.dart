import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:laaqo/app/router/app_router.dart';
import 'package:laaqo/features/auth/presentation/auth_callback_error_page.dart';

GoRouter _buildRouter({String? error, String? errorCode, String? email}) {
  return GoRouter(
    initialLocation: Uri(
      path: AppRoutes.authCallback,
      queryParameters: {
        if (error != null) 'error': error,
        if (errorCode != null) 'error_code': errorCode,
        if (email != null) 'email': email,
      },
    ).toString(),
    routes: [
      GoRoute(
        path: AppRoutes.authCallback,
        builder: (context, state) => AuthCallbackErrorPage(
          error: state.uri.queryParameters['error'],
          errorCode: state.uri.queryParameters['error_code'],
          email: state.uri.queryParameters['email'],
        ),
      ),
      GoRoute(
        path: AppRoutes.verifyEmail,
        builder: (context, state) => Scaffold(
            body: Text(
                'Verify email placeholder: ${state.uri.queryParameters['email']}')),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) =>
            const Scaffold(body: Text('Register placeholder')),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) =>
            const Scaffold(body: Text('Login placeholder')),
      ),
    ],
  );
}

void main() {
  group('mapAuthCallbackError', () {
    test('otp_expired should map to "Link Verifikasi Kedaluwarsa"', () {
      final info = mapAuthCallbackError(
          error: 'access_denied', errorCode: 'otp_expired');
      expect(info.title, 'Link Verifikasi Kedaluwarsa');
    });

    test('access_denied alone should map to "Verifikasi Email Tidak Berhasil"',
        () {
      final info =
          mapAuthCallbackError(error: 'access_denied', errorCode: null);
      expect(info.title, 'Verifikasi Email Tidak Berhasil');
    });

    test('invalid_token should map to "Link Verifikasi Tidak Valid"', () {
      final info =
          mapAuthCallbackError(error: null, errorCode: 'invalid_token');
      expect(info.title, 'Link Verifikasi Tidak Valid');
    });

    test('invalid_request should map to "Link Verifikasi Tidak Valid"', () {
      final info =
          mapAuthCallbackError(error: null, errorCode: 'invalid_request');
      expect(info.title, 'Link Verifikasi Tidak Valid');
    });

    test('an unrecognized error should map to the generic message', () {
      final info =
          mapAuthCallbackError(error: 'server_error', errorCode: 'unknown');
      expect(info.title, 'Verifikasi Email Gagal');
    });
  });

  group('AuthCallbackErrorPage', () {
    testWidgets('should show the otp_expired title and message',
        (tester) async {
      await tester.pumpWidget(MaterialApp.router(
        routerConfig:
            _buildRouter(error: 'access_denied', errorCode: 'otp_expired'),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Link Verifikasi Kedaluwarsa'), findsOneWidget);
    });

    testWidgets(
        '"Kirim Ulang Email" should go to Verify Email with the email when known',
        (tester) async {
      await tester.pumpWidget(MaterialApp.router(
        routerConfig: _buildRouter(
          error: 'access_denied',
          errorCode: 'otp_expired',
          email: 'budi@example.com',
        ),
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Kirim Ulang Email'));
      await tester.pumpAndSettle();

      expect(find.text('Verify email placeholder: budi@example.com'),
          findsOneWidget);
    });

    testWidgets(
        '"Kirim Ulang Email" should fall back to Register when the email is unknown',
        (tester) async {
      await tester.pumpWidget(MaterialApp.router(
        routerConfig:
            _buildRouter(error: 'access_denied', errorCode: 'otp_expired'),
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Kirim Ulang Email'));
      await tester.pumpAndSettle();

      expect(find.text('Register placeholder'), findsOneWidget);
    });

    testWidgets('"Kembali ke Login" should navigate to login', (tester) async {
      await tester.pumpWidget(MaterialApp.router(
        routerConfig:
            _buildRouter(error: 'access_denied', errorCode: 'otp_expired'),
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Kembali ke Login'));
      await tester.pumpAndSettle();

      expect(find.text('Login placeholder'), findsOneWidget);
    });

    testWidgets('a generic/unrecognized error should show the generic title',
        (tester) async {
      await tester.pumpWidget(MaterialApp.router(
        routerConfig: _buildRouter(error: 'server_error'),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Verifikasi Email Gagal'), findsOneWidget);
    });
  });
}
