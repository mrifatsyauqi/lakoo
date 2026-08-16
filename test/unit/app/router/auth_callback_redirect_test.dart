import 'package:flutter_test/flutter_test.dart';
import 'package:laaqo/app/router/app_router.dart';
import 'package:laaqo/app/router/auth_callback_redirect.dart';

void main() {
  group('authCallbackRedirect', () {
    test(
        'should redirect to /auth/callback when the real (pre-hash) URL '
        'carries error query parameters', () {
      final result = authCallbackRedirect(
        baseUri: Uri.parse(
            'https://glowing-carnival.app.github.dev/?error=access_denied&error_code=otp_expired&error_description=Email+link+is+invalid+or+has+expired'),
        hashUri: Uri.parse('/'),
        matchedLocation: '/',
      );

      expect(result, isNotNull);
      final redirected = Uri.parse(result!);
      expect(redirected.path, AppRoutes.authCallback);
      expect(redirected.queryParameters['error'], 'access_denied');
      expect(redirected.queryParameters['error_code'], 'otp_expired');
      expect(redirected.queryParameters['error_description'],
          'Email link is invalid or has expired');
    });

    test(
        'should fall back to the hash-portion query when the real URL has '
        'no error but the hash does (defensive fragment-style case)', () {
      final result = authCallbackRedirect(
        baseUri: Uri.parse('https://app.example.com/'),
        hashUri: Uri.parse('/?error=invalid_token&error_code=invalid_token'),
        matchedLocation: '/',
      );

      expect(result, isNotNull);
      final redirected = Uri.parse(result!);
      expect(redirected.path, AppRoutes.authCallback);
      expect(redirected.queryParameters['error'], 'invalid_token');
    });

    test('should return null when neither URL carries an error (normal nav)',
        () {
      final result = authCallbackRedirect(
        baseUri: Uri.parse('https://app.example.com/'),
        hashUri: Uri.parse('/auth/welcome'),
        matchedLocation: '/auth/welcome',
      );

      expect(result, isNull);
    });

    test(
        'should return null when already on /auth/callback, even if the '
        'real URL still carries the error (prevents a redirect loop)', () {
      final result = authCallbackRedirect(
        baseUri: Uri.parse(
            'https://app.example.com/?error=access_denied&error_code=otp_expired'),
        hashUri: Uri.parse('/auth/callback?error=access_denied'),
        matchedLocation: AppRoutes.authCallback,
      );

      expect(result, isNull);
    });

    test('should return null after a successful confirmation (no error key)',
        () {
      // supabase_flutter's own detectSessionInUri consumes success tokens
      // before this ever runs; simulate the resulting "nothing interesting
      // here" state to confirm this helper does not interfere.
      final result = authCallbackRedirect(
        baseUri: Uri.parse('https://app.example.com/'),
        hashUri: Uri.parse('/dashboard/overview'),
        matchedLocation: '/dashboard/overview',
      );

      expect(result, isNull);
    });
  });
}
