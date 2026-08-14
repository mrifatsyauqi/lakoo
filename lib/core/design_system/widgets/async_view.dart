import 'package:flutter/material.dart';

import '../../error/app_error.dart';
import '../../utils/view_state.dart';
import '../tokens/spacing_tokens.dart';
import '../tokens/typography_tokens.dart';

/// Renders a [ViewState] with the shared loading/empty/error/success
/// treatment so every screen looks and behaves consistently
/// (ARCHITECTURE_LAAQO_v2.0.md SS34, DEVELOPMENT_RULES_LAAQO_v2.0.md SS30).
class AsyncView<T> extends StatelessWidget {
  const AsyncView({
    required this.state,
    required this.builder,
    this.emptyMessage = 'Belum ada data.',
    this.onRetry,
    super.key,
  });

  final ViewState<T> state;
  final Widget Function(BuildContext context, T data) builder;
  final String emptyMessage;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return state.when(
      initial: () => const SizedBox.shrink(),
      loading: () => const Center(child: CircularProgressIndicator()),
      success: (data) => builder(context, data),
      empty: () => _Message(text: emptyMessage),
      error: (error) => _Message(text: _messageFor(error), onRetry: onRetry),
    );
  }

  String _messageFor(AppError error) => error.message;
}

class _Message extends StatelessWidget {
  const _Message({required this.text, this.onRetry});

  final String text;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(LaaqoSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(text,
                style: LaaqoTypography.bodySecondary,
                textAlign: TextAlign.center),
            if (onRetry != null) ...[
              const SizedBox(height: LaaqoSpacing.md),
              TextButton(onPressed: onRetry, child: const Text('Coba lagi')),
            ],
          ],
        ),
      ),
    );
  }
}
