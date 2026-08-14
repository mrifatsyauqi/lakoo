import 'package:flutter/material.dart';

import '../../core/design_system/tokens/spacing_tokens.dart';
import '../../core/design_system/tokens/typography_tokens.dart';

/// Marks a route that exists in the navigation skeleton
/// (BLUEPRINT_LAAQO_v2.0.md SS53) but whose feature ships in a later phase.
///
/// Every top-level route group must resolve to *something* renderable now,
/// so the router itself is exercised end-to-end even though feature screens
/// arrive incrementally in later Phase implementations.
class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage({required this.title, required this.phase, super.key});

  final String title;
  final String phase;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(LaaqoSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, style: LaaqoTypography.heading2),
              const SizedBox(height: LaaqoSpacing.xs),
              Text(phase,
                  style: LaaqoTypography.bodySecondary,
                  textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}
