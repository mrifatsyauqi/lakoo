import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../core/design_system/tokens/spacing_tokens.dart';
import '../../../core/design_system/tokens/typography_tokens.dart';
import '../../../core/design_system/widgets/lakoo_button.dart';
import '../../../core/utils/view_state.dart';
import '../application/register_controller.dart';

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

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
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
    });

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.go(AppRoutes.welcome)),
      ),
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
                    const Text('Daftar Akun Lakoo',
                        style: LakooTypography.heading1),
                    const SizedBox(height: LakooSpacing.xs),
                    const Text(
                      'Mulai buka toko fashion online Anda.',
                      style: LakooTypography.bodySecondary,
                    ),
                    const SizedBox(height: LakooSpacing.xxl),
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
                    const SizedBox(height: LakooSpacing.md),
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
                      obscureText: true,
                      autofillHints: const [AutofillHints.newPassword],
                      decoration:
                          const InputDecoration(labelText: 'Kata Sandi'),
                      validator: (value) => (value == null || value.length < 8)
                          ? 'Kata sandi minimal 8 karakter.'
                          : null,
                      onFieldSubmitted: (_) => _submit(),
                    ),
                    const SizedBox(height: LakooSpacing.xl),
                    LakooButton(
                        label: 'Daftar',
                        isLoading: isLoading,
                        onPressed: _submit),
                    const SizedBox(height: LakooSpacing.md),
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
