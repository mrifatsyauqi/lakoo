import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../core/design_system/tokens/spacing_tokens.dart';
import '../../../core/design_system/widgets/laaqo_button.dart';
import '../application/onboarding_flow_controller.dart';
import 'widgets/onboarding_scaffold.dart';

/// Screens 07 "Create Store" and 08 "Store Category"
/// (LAAQO_PHASE_2_UI_UX_DESIGN_BRIEF_v1.0.md SS5), combined into a single
/// form -- Phase 2 has no dedicated category taxonomy feature (products are
/// out of scope), so category is a plain field on this form rather than
/// its own route.
class CreateStorePage extends ConsumerStatefulWidget {
  const CreateStorePage({super.key});

  @override
  ConsumerState<CreateStorePage> createState() => _CreateStorePageState();
}

class _CreateStorePageState extends ConsumerState<CreateStorePage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;

  // Example controlled list per LAAQO_PHASE_2_UI_UX_DESIGN_BRIEF_v1.0.md
  // SS5 -- "Final categories must follow the official product/domain
  // specification" once Phase 3 (Catalog) defines one.
  static const _categories = [
    'Fashion',
    'Beauty',
    'Food & Beverage',
    'Electronics',
    'Home & Living',
    'Services',
    'Other',
  ];
  String _category = _categories.first;

  @override
  void initState() {
    super.initState();
    final formState = ref.read(onboardingFlowControllerProvider);
    _nameController = TextEditingController(text: formState.storeName);
    if (formState.storeCategory.isNotEmpty &&
        _categories.contains(formState.storeCategory)) {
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
    return OnboardingScaffold(
      title: 'Buat toko Anda',
      subtitle: 'Mulai bangun toko online Anda.',
      currentStep: 2,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nama Toko',
                hintText: 'contoh: Budi Fashion',
              ),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Nama toko wajib diisi.'
                  : null,
            ),
            const SizedBox(height: LaaqoSpacing.md),
            DropdownButtonFormField<String>(
              value: _category,
              decoration: const InputDecoration(labelText: 'Kategori Toko'),
              items: _categories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _category = value);
              },
            ),
            const SizedBox(height: LaaqoSpacing.xl),
            LaaqoButton(label: 'Lanjutkan', onPressed: _continue),
          ],
        ),
      ),
    );
  }
}
