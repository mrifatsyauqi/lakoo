import 'package:flutter/material.dart';

import '../../../core/design_system/responsive/breakpoints.dart';
import '../../../core/design_system/tokens/color_tokens.dart';
import '../../../core/design_system/tokens/spacing_tokens.dart';
import '../../../core/design_system/tokens/typography_tokens.dart';
import '../../../core/design_system/widgets/laqoo_button.dart';
import 'store_switcher.dart';

/// Screens 19-20 "Dashboard First Entry" / "Setup Checklist"
/// (LAQOO_PHASE_2_UI_UX_DESIGN_BRIEF_v1.0.md SS11). The checklist items
/// beyond "Store created" reference future-phase modules (product, payment,
/// shipping) and are intentionally inert here -- SS11: "Do not overload
/// first dashboard view."
class DashboardOverviewPage extends StatelessWidget {
  const DashboardOverviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    final maxWidth = context.isMobile ? double.infinity : 560.0;

    return Scaffold(
      appBar: AppBar(title: const StoreSwitcher()),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(LaqooSpacing.xl),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Selamat datang di Laqoo 👋',
                      style: LaqooTypography.heading1),
                  const SizedBox(height: LaqooSpacing.xs),
                  const Text('Toko Anda sudah siap.',
                      style: LaqooTypography.bodySecondary),
                  const SizedBox(height: LaqooSpacing.lg),
                  LaqooButton(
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
                  const SizedBox(height: LaqooSpacing.xxl),
                  const Text('Langkah Berikutnya',
                      style: LaqooTypography.heading3),
                  const SizedBox(height: LaqooSpacing.md),
                  const _ChecklistItem(label: 'Toko dibuat', isDone: true),
                  const _ChecklistItem(label: 'Tambah produk pertama'),
                  const _ChecklistItem(label: 'Atur metode pembayaran'),
                  const _ChecklistItem(label: 'Atur pengiriman'),
                  const _ChecklistItem(label: 'Lengkapi profil toko'),
                ],
              ),
            ),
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
    return Semantics(
      label: isDone ? '$label, selesai' : '$label, belum selesai',
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: LaqooSpacing.xs),
        child: Row(
          children: [
            Icon(
              isDone ? Icons.check_circle : Icons.radio_button_unchecked,
              color: isDone ? LaqooColors.success : LaqooColors.textSecondary,
            ),
            const SizedBox(width: LaqooSpacing.sm),
            Expanded(child: Text(label, style: LaqooTypography.body)),
          ],
        ),
      ),
    );
  }
}
