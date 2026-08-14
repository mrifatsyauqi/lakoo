import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/tokens/spacing_tokens.dart';
import '../../../core/design_system/tokens/typography_tokens.dart';
import '../../store/application/store_providers.dart';

/// Screen 21 "Store Switcher" foundation
/// (LAAQO_PHASE_2_UI_UX_DESIGN_BRIEF_v1.0.md SS13: "Budi Fashion ▼"). MVP is
/// `1 Tenant = 1 Store`, so tapping only surfaces a "coming later" notice,
/// but this is its own reusable widget (not inlined into the app bar) so
/// multi-store selection can be added later without a rewrite.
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
        return InkWell(
          onTap: () {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(const SnackBar(
                content: Text('Multi-toko hadir di fase berikutnya.'),
              ));
          },
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  store.name,
                  style: LaaqoTypography.heading3,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: LaaqoSpacing.xxs),
              const Icon(Icons.expand_more, size: 20),
            ],
          ),
        );
      },
    );
  }
}
