import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../core/design_system/tokens/spacing_tokens.dart';
import '../../../core/design_system/tokens/typography_tokens.dart';
import '../../../core/design_system/widgets/laaqo_button.dart';
import '../../../core/utils/view_state.dart';
import '../application/register_controller.dart';
import 'provider_unavailable_page.dart';

/// Screen 03 "Register" (PROMPT_02 SS18).
class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    ref.read(registerControllerProvider.notifier).submit(
          email: _emailController.text.trim(),
          password: _passwordController.text,
          fullName: _nameController.text.trim(),
        );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(registerControllerProvider);
    final isLoading = state is ViewLoading;

    ref.listen(registerControllerProvider, (previous, next) {
      if (next case ViewError(:final error)) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(error.message)));
      }
      if (next case ViewSuccess(:final data)) {
        if (data.emailConfirmationRequired) {
          // No session yet -- the session-driven router redirect never
          // fires, so this screen must navigate itself (PROMPT_02 "Verify
          // Email"). Once the user confirms and signs in, session-driven
          // redirect takes back over as usual.
          context.go(Uri(
            path: AppRoutes.verifyEmail,
            queryParameters: {'email': data.user.email ?? ''},
          ).toString());
        }
        // Session already established: authStateProvider will emit and the
        // existing router redirect sends the user onward -- no manual
        // navigation here (see app_router.dart's session-driven redirect).
      }
    });

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.go(AppRoutes.welcome)),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(LaaqoSpacing.xl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Daftar Akun Laaqo',
                        style: LaaqoTypography.heading1),
                    const SizedBox(height: LaaqoSpacing.xs),
                    const Text(
                      'Mulai buka toko fashion online Anda.',
                      style: LaaqoTypography.bodySecondary,
                    ),
                    const SizedBox(height: LaaqoSpacing.xxl),
                    TextFormField(
                      controller: _nameController,
                      autofillHints: const [AutofillHints.name],
                      decoration:
                          const InputDecoration(labelText: 'Nama Lengkap'),
                      validator: (value) =>
                          (value == null || value.trim().isEmpty)
                              ? 'Nama wajib diisi.'
                              : null,
                    ),
                    const SizedBox(height: LaaqoSpacing.md),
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
                    const SizedBox(height: LaaqoSpacing.md),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      autofillHints: const [AutofillHints.newPassword],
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
                      validator: (value) => (value == null || value.length < 8)
                          ? 'Kata sandi minimal 8 karakter.'
                          : null,
                    ),
                    const SizedBox(height: LaaqoSpacing.md),
                    TextFormField(
                      controller: _confirmPasswordController,
                      obscureText: _obscureConfirmPassword,
                      autofillHints: const [AutofillHints.newPassword],
                      decoration: InputDecoration(
                        labelText: 'Konfirmasi Kata Sandi',
                        suffixIcon: IconButton(
                          icon: Icon(_obscureConfirmPassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined),
                          tooltip: _obscureConfirmPassword
                              ? 'Tampilkan kata sandi'
                              : 'Sembunyikan kata sandi',
                          onPressed: () => setState(() =>
                              _obscureConfirmPassword =
                                  !_obscureConfirmPassword),
                        ),
                      ),
                      validator: (value) => (value != _passwordController.text)
                          ? 'Kata sandi tidak cocok.'
                          : null,
                      onFieldSubmitted: (_) => _submit(),
                    ),
                    const SizedBox(height: LaaqoSpacing.xl),
                    LaaqoButton(
                        label: 'Daftar',
                        isLoading: isLoading,
                        onPressed: _submit),
                    const SizedBox(height: LaaqoSpacing.md),
                    OutlinedButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const ProviderUnavailablePage(
                              providerLabel: 'Google'),
                        ),
                      ),
                      child: const Text('Daftar dengan Google'),
                    ),
                    const SizedBox(height: LaaqoSpacing.xs),
                    OutlinedButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const ProviderUnavailablePage(
                              providerLabel: 'WhatsApp'),
                        ),
                      ),
                      child: const Text('Daftar dengan WhatsApp'),
                    ),
                    const SizedBox(height: LaaqoSpacing.md),
                    TextButton(
                      onPressed: () => context.go(AppRoutes.login),
                      child: const Text('Sudah punya akun? Masuk'),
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
