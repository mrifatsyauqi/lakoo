import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../core/design_system/tokens/color_tokens.dart';
import '../../../core/design_system/tokens/spacing_tokens.dart';
import '../../../core/design_system/tokens/typography_tokens.dart';
import '../../../core/design_system/widgets/laaqo_button.dart';
import '../../../core/error/app_error.dart';
import '../../../core/utils/view_state.dart';
import '../application/verify_email_controller.dart';

const _resendCooldown = Duration(seconds: 30);

/// Screen shown right after registration when Supabase did not return a
/// session -- i.e. email confirmation is required
/// (`mailer_autoconfirm = false`). Session-driven router redirect can't get
/// the user here on its own since no session exists yet, so
/// `RegisterPage` navigates here explicitly; from here on, the user must
/// confirm via the emailed link and then sign in manually.
class VerifyEmailPage extends ConsumerStatefulWidget {
  const VerifyEmailPage({required this.email, super.key});

  final String email;

  @override
  ConsumerState<VerifyEmailPage> createState() => _VerifyEmailPageState();
}

class _VerifyEmailPageState extends ConsumerState<VerifyEmailPage> {
  Timer? _cooldownTimer;
  int _cooldownSeconds = 0;

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    super.dispose();
  }

  void _startCooldown() {
    _cooldownTimer?.cancel();
    setState(() => _cooldownSeconds = _resendCooldown.inSeconds);
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_cooldownSeconds <= 1) {
        timer.cancel();
        setState(() => _cooldownSeconds = 0);
      } else {
        setState(() => _cooldownSeconds -= 1);
      }
    });
  }

  void _resend() {
    if (_cooldownSeconds > 0) return;
    _startCooldown();
    ref.read(verifyEmailControllerProvider.notifier).resend(widget.email);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(verifyEmailControllerProvider);
    final isLoading = state is ViewLoading;

    ref.listen(verifyEmailControllerProvider, (previous, next) {
      final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
      if (next is ViewSuccess) {
        messenger.showSnackBar(const SnackBar(
            content: Text('Email verifikasi telah dikirim ulang.')));
      }
      if (next case ViewError(:final error)) {
        // Rate-limit gets its own curated message; every other failure
        // (network, validation, ...) keeps the original generic one rather
        // than surfacing raw Supabase error text (SECURITY_LAAQO_v2.0.md
        // SS12).
        messenger.showSnackBar(SnackBar(
            content: Text(error is RateLimitError
                ? error.message
                : 'Tidak dapat mengirim ulang email. Silakan coba lagi.')));
      }
    });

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
                  const Icon(Icons.mark_email_unread_outlined,
                      size: 48, color: LaaqoColors.primary),
                  const SizedBox(height: LaaqoSpacing.md),
                  const Text('Periksa Email Anda',
                      style: LaaqoTypography.heading1,
                      textAlign: TextAlign.center),
                  const SizedBox(height: LaaqoSpacing.xs),
                  const Text(
                    'Kami telah mengirim link verifikasi ke email Anda.',
                    style: LaaqoTypography.bodySecondary,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: LaaqoSpacing.md),
                  Text(widget.email,
                      style: LaaqoTypography.heading3,
                      textAlign: TextAlign.center),
                  const SizedBox(height: LaaqoSpacing.md),
                  const Text(
                    'Silakan buka email Anda dan klik link verifikasi untuk '
                    'mengaktifkan akun.',
                    style: LaaqoTypography.body,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: LaaqoSpacing.xl),
                  LaaqoButton(
                    label: 'Sudah Verifikasi? Masuk',
                    onPressed: () => context.go(AppRoutes.login),
                  ),
                  const SizedBox(height: LaaqoSpacing.md),
                  OutlinedButton(
                    onPressed:
                        (_cooldownSeconds > 0 || isLoading) ? null : _resend,
                    child: Text(_cooldownSeconds > 0
                        ? 'Kirim Ulang Email (${_cooldownSeconds}s)'
                        : 'Kirim Ulang Email'),
                  ),
                  const SizedBox(height: LaaqoSpacing.md),
                  TextButton(
                    onPressed: () => context.go(AppRoutes.register),
                    child: const Text('Kembali ke Daftar'),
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
