import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../core/design_system/tokens/spacing_tokens.dart';
import '../../../core/design_system/tokens/typography_tokens.dart';
import '../../../core/design_system/widgets/lakoo_button.dart';
import '../../../core/utils/view_state.dart';
import '../application/login_controller.dart';
import 'provider_unavailable_page.dart';

/// Email/password login screen -- Phase 1 foundation slice of
/// UI_UX_DESIGN_BRIEF_LAKOO_v2.0.md's auth flow. Google/WhatsApp entry
/// points are added once those providers are implemented.
class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    ref.read(loginControllerProvider.notifier).submit(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(loginControllerProvider);
    final isLoading = state is ViewLoading;

    ref.listen(loginControllerProvider, (previous, next) {
      if (next case ViewError(:final error)) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(error.message)));
      }
    });

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(LakooSpacing.xl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Masuk ke Lakoo',
                        style: LakooTypography.heading1),
                    const SizedBox(height: LakooSpacing.xs),
                    const Text(
                      'Kelola toko Anda dari satu tempat.',
                      style: LakooTypography.bodySecondary,
                    ),
                    const SizedBox(height: LakooSpacing.xxl),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      decoration: const InputDecoration(labelText: 'Email'),
                      validator: (value) =>
                          (value == null || value.trim().isEmpty)
                              ? 'Email wajib diisi.'
                              : null,
                    ),
                    const SizedBox(height: LakooSpacing.md),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      autofillHints: const [AutofillHints.password],
                      decoration: InputDecoration(
                        labelText: 'Kata Sandi',
                        suffixIcon: IconButton(
                          icon: Icon(_obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined),
                          tooltip: _obscurePassword
                              ? 'Tampilkan kata sandi'
                              : 'Sembunyikan kata sandi',
                          onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword),
                        ),
                      ),
                      validator: (value) => (value == null || value.isEmpty)
                          ? 'Kata sandi wajib diisi.'
                          : null,
                      onFieldSubmitted: (_) => _submit(),
                    ),
                    const SizedBox(height: LakooSpacing.xl),
                    LakooButton(
                        label: 'Masuk',
                        isLoading: isLoading,
                        onPressed: _submit),
                    const SizedBox(height: LakooSpacing.md),
                    OutlinedButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const ProviderUnavailablePage(
                              providerLabel: 'Google'),
                        ),
                      ),
                      child: const Text('Masuk dengan Google'),
                    ),
                    const SizedBox(height: LakooSpacing.xs),
                    OutlinedButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const ProviderUnavailablePage(
                              providerLabel: 'WhatsApp'),
                        ),
                      ),
                      child: const Text('Masuk dengan WhatsApp'),
                    ),
                    const SizedBox(height: LakooSpacing.md),
                    TextButton(
                      onPressed: () => context.go(AppRoutes.register),
                      child: const Text('Belum punya akun? Daftar'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
