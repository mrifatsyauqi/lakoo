import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/application/auth_providers.dart';

/// Screen 23 "More Menu" (PROMPT_02 SS18). Only Phase-2-ready destinations
/// are functional (PROMPT_02 SS20) -- store profile/settings entries are
/// listed as controlled placeholders until their owning features ship.
class MorePage extends ConsumerWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lainnya')),
      body: ListView(
        children: [
          const ListTile(
            leading: Icon(Icons.storefront_outlined),
            title: Text('Profil Toko'),
            subtitle: Text('Hadir di fase berikutnya'),
            enabled: false,
          ),
          const ListTile(
            leading: Icon(Icons.settings_outlined),
            title: Text('Pengaturan'),
            subtitle: Text('Hadir di fase berikutnya'),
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
