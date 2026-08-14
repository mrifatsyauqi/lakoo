import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../store/application/store_providers.dart';

/// Screen 21 "Store Switcher" foundation (PROMPT_02 SS21): MVP is
/// `1 Tenant = 1 Store`, so this only displays the current store's name,
/// but is built as its own reusable widget (not inlined into the app bar)
/// so multi-store selection can be added later without a rewrite.
class StoreSwitcher extends ConsumerWidget {
  const StoreSwitcher({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storeAsync = ref.watch(currentStoreProvider);

    return storeAsync.when(
      loading: () => const SizedBox(
        width: 16,
        height: 16,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
      error: (error, stack) => const SizedBox.shrink(),
      data: (result) {
        final store = result.valueOrNull;
        if (store == null) return const SizedBox.shrink();
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.storefront_outlined, size: 20),
            const SizedBox(width: 8),
            Text(store.name, overflow: TextOverflow.ellipsis),
          ],
        );
      },
    );
  }
}
