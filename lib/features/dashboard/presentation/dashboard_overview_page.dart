import 'package:flutter/material.dart';

import '../../../core/design_system/tokens/spacing_tokens.dart';
import '../../../core/design_system/tokens/typography_tokens.dart';
import '../../../core/design_system/widgets/lakoo_button.dart';
import 'store_switcher.dart';

/// Screens 19-20 "Dashboard First Entry" / "Setup Checklist" (PROMPT_02
/// SS18, SS24). The checklist items beyond "Store created" reference
/// future-phase modules (product, payment, shipping) and are intentionally
/// inert here -- PROMPT_02 SS24: "Do not implement the actual future
/// product/payment/shipping modules in Phase 2."
class DashboardOverviewPage extends StatelessWidget {
  const DashboardOverviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const StoreSwitcher()),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(LakooSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Selamat datang di Lakoo',
                  style: LakooTypography.heading1),
              const SizedBox(height: LakooSpacing.xs),
              const Text('Toko Anda sudah siap.',
                  style: LakooTypography.bodySecondary),
              const SizedBox(height: LakooSpacing.lg),
              LakooButton(
                label: 'Kustomisasi Toko',
                onPressed: () {
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(const SnackBar(
                      content: Text(
                          'Kustomisasi tema lengkap hadir di fase berikutnya.'),
                    ));
                },
              ),
              const SizedBox(height: LakooSpacing.xxl),
              const Text('Langkah Berikutnya', style: LakooTypography.heading3),
              const SizedBox(height: LakooSpacing.md),
              const _ChecklistItem(label: 'Toko dibuat', isDone: true),
              const _ChecklistItem(label: 'Tambah produk pertama'),
              const _ChecklistItem(label: 'Atur metode pembayaran'),
              const _ChecklistItem(label: 'Atur pengiriman'),
              const _ChecklistItem(label: 'Lengkapi profil toko'),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChecklistItem extends StatelessWidget {
  const _ChecklistItem({required this.label, this.isDone = false});

  final String label;
  final bool isDone;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: LakooSpacing.xs),
      child: Row(
        children: [
          Icon(
            isDone ? Icons.check_circle : Icons.radio_button_unchecked,
            color: isDone ? Colors.green : Colors.grey,
          ),
          const SizedBox(width: LakooSpacing.sm),
          Text(label, style: LakooTypography.body),
        ],
      ),
    );
  }
}
