import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../core/design_system/tokens/color_tokens.dart';
import '../../../core/design_system/tokens/spacing_tokens.dart';
import '../../../core/design_system/tokens/typography_tokens.dart';
import '../../../core/design_system/widgets/laaqo_button.dart';
import '../../../core/platform/browser_url_cleaner.dart';

/// Human-readable title/message for a Supabase Auth callback error.
class AuthCallbackErrorInfo {
  const AuthCallbackErrorInfo({required this.title, required this.message});

  final String title;
  final String message;
}

/// Maps a Supabase Auth callback's `error`/`error_code` query parameters
/// to Laaqo-branded copy. Pure and unit-testable on its own -- the page
/// itself only wires this to the actual route parameters.
///
/// `error_code` is checked first since it is the more specific signal
/// (Supabase's own `otp_expired` case still carries the broader
/// `error=access_denied`, and the specific code is the one worth
/// distinguishing in the UI).
AuthCallbackErrorInfo mapAuthCallbackError({String? error, String? errorCode}) {
  switch (errorCode) {
    case 'otp_expired':
      return const AuthCallbackErrorInfo(
        title: 'Link Verifikasi Kedaluwarsa',
        message:
            'Link verifikasi email ini sudah tidak berlaku atau sudah pernah digunakan.',
      );
    case 'invalid_token':
    case 'invalid_request':
      return const AuthCallbackErrorInfo(
        title: 'Link Verifikasi Tidak Valid',
        message: 'Link verifikasi email ini tidak valid.',
      );
  }

  if (error == 'access_denied') {
    return const AuthCallbackErrorInfo(
      title: 'Verifikasi Email Tidak Berhasil',
      message: 'Verifikasi email Anda tidak dapat diselesaikan.',
    );
  }

  return const AuthCallbackErrorInfo(
    title: 'Verifikasi Email Gagal',
    message: 'Terjadi kesalahan saat memverifikasi email Anda.',
  );
}

/// Shown when Supabase redirects back from an email confirmation link
/// with an error (expired, already used, denied, ...), reached only via
/// [authCallbackRedirect] intercepting the raw
/// `?error=...&error_code=...` Supabase appends to the app's real URL.
///
/// Deliberately does not attempt to establish a session itself -- a
/// callback *error* means Supabase did not create one. Successful
/// confirmations never reach this page; they are handled entirely by
/// `supabase_flutter`'s built-in `detectSessionInUri`, which updates
/// [authStateProvider] and lets the existing session-driven GoRouter
/// redirect take the user to onboarding/dashboard (PROMPT_02 SS30: "Do
/// not create a second router" / do not add competing navigation).
class AuthCallbackErrorPage extends StatefulWidget {
  const AuthCallbackErrorPage({
    required this.error,
    required this.errorCode,
    this.email,
    super.key,
  });

  final String? error;
  final String? errorCode;

  /// Only ever populated if a caller manually appends `?email=...` to the
  /// callback URL -- Supabase's own error redirect never includes it. When
  /// absent, "Kirim Ulang Email" falls back to Register instead of
  /// Verify Email, per the safe-fallback requirement.
  final String? email;

  @override
  State<AuthCallbackErrorPage> createState() => _AuthCallbackErrorPageState();
}

class _AuthCallbackErrorPageState extends State<AuthCallbackErrorPage> {
  @override
  void initState() {
    super.initState();
    // Strip the error query string from the real browser URL now that it
    // has been shown, so navigating away (Login/Register) doesn't get
    // redirected straight back here by authCallbackRedirect.
    clearBrowserQueryParameters();
  }

  @override
  Widget build(BuildContext context) {
    final info =
        mapAuthCallbackError(error: widget.error, errorCode: widget.errorCode);
    final email = widget.email;
    final hasEmail = email != null && email.isNotEmpty;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(LaaqoSpacing.xl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline,
                      size: 48, color: LaaqoColors.error),
                  const SizedBox(height: LaaqoSpacing.md),
                  Text(info.title,
                      style: LaaqoTypography.heading1,
                      textAlign: TextAlign.center),
                  const SizedBox(height: LaaqoSpacing.xs),
                  Text(info.message,
                      style: LaaqoTypography.bodySecondary,
                      textAlign: TextAlign.center),
                  const SizedBox(height: LaaqoSpacing.md),
                  const Text(
                    'Silakan kirim ulang email verifikasi untuk mendapatkan '
                    'link baru.',
                    style: LaaqoTypography.body,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: LaaqoSpacing.xl),
                  LaaqoButton(
                    label: 'Kirim Ulang Email',
                    onPressed: () => context.go(hasEmail
                        ? Uri(
                            path: AppRoutes.verifyEmail,
                            queryParameters: {'email': email},
                          ).toString()
                        : AppRoutes.register),
                  ),
                  const SizedBox(height: LaaqoSpacing.md),
                  OutlinedButton(
                    onPressed: () => context.go(AppRoutes.login),
                    child: const Text('Kembali ke Login'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
