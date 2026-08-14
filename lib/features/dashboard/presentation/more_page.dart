import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/application/auth_providers.dart';

/// Screen 23 "More Menu" (LAQOO_PHASE_2_UI_UX_DESIGN_BRIEF_v1.0.md SS12:
/// "More contains future modules"). Only Phase-2-ready destinations are
/// functional (PROMPT_02B SS11) -- every module the brief lists here
/// belongs to a later phase, so each is a disabled, honestly-labeled
/// placeholder rather than a fake-functional entry.
class MorePage extends ConsumerWidget {
  const MorePage({super.key});

  static const _futureModules = [
    ('Profil Toko', Icons.storefront_outlined),
    ('Inventaris', Icons.inventory_2_outlined),
    ('Pelanggan', Icons.people_outline),
    ('CRM', Icons.support_agent_outlined),
    ('Marketing', Icons.campaign_outlined),
    ('WhatsApp', Icons.chat_outlined),
    ('Tema', Icons.palette_outlined),
    ('Analitik', Icons.bar_chart_outlined),
    ('Tagihan', Icons.receipt_long_outlined),
    ('Pengaturan Toko', Icons.settings_outlined),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lainnya')),
      body: ListView(
        children: [
          for (final (label, icon) in _futureModules)
            ListTile(
              leading: Icon(icon),
              title: Text(label),
              subtitle: const Text('Hadir di fase berikutnya'),
              enabled: false,
            ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Keluar'),
            onTap: () => ref.read(authRepositoryProvider).signOut(),
          ),
        ],
      ),
    );
  }
}
