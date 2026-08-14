import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../core/design_system/tokens/spacing_tokens.dart';
import '../../../core/design_system/tokens/typography_tokens.dart';
import '../../../core/design_system/widgets/lakoo_button.dart';
import '../application/onboarding_flow_controller.dart';

/// Screens 07 "Create Store" and 08 "Store Category" (PROMPT_02 SS18),
/// combined into a single form -- Phase 2 has no dedicated category
/// taxonomy feature (products are out of scope), so category is a plain
/// field on this form rather than its own route.
class CreateStorePage extends ConsumerStatefulWidget {
  const CreateStorePage({super.key});

  @override
  ConsumerState<CreateStorePage> createState() => _CreateStorePageState();
}

class _CreateStorePageState extends ConsumerState<CreateStorePage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;

  static const _categories = [
    'Fashion Wanita',
    'Fashion Pria',
    'Fashion Anak',
    'Aksesoris',
    'Lainnya',
  ];
  String _category = _categories.first;

  @override
  void initState() {
    super.initState();
    final formState = ref.read(onboardingFlowControllerProvider);
    _nameController = TextEditingController(text: formState.storeName);
    if (formState.storeCategory.isNotEmpty) {
      _category = formState.storeCategory;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _continue() {
    if (!_formKey.currentState!.validate()) return;
    final controller = ref.read(onboardingFlowControllerProvider.notifier);
    controller.setStoreName(_nameController.text.trim());
    controller.setStoreCategory(_category);
    context.go(AppRoutes.onboardingChooseUrl);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buat Toko')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(LakooSpacing.xl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Ceritakan tentang toko Anda',
                        style: LakooTypography.heading2),
                    const SizedBox(height: LakooSpacing.xl),
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(labelText: 'Nama Toko'),
                      validator: (value) =>
                          (value == null || value.trim().isEmpty)
                              ? 'Nama toko wajib diisi.'
                              : null,
                    ),
                    const SizedBox(height: LakooSpacing.md),
                    DropdownButtonFormField<String>(
                      value: _category,
                      decoration: const InputDecoration(labelText: 'Kategori'),
                      items: _categories
                          .map(
                              (c) => DropdownMenuItem(value: c, child: Text(c)))
                          .toList(),
                      onChanged: (value) {
                        if (value != null) setState(() => _category = value);
                      },
                    ),
                    const SizedBox(height: LakooSpacing.xl),
                    LakooButton(label: 'Lanjutkan', onPressed: _continue),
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
