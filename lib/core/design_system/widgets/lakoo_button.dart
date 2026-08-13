import 'package:flutter/material.dart';

/// Primary call-to-action button.
///
/// Enforces the minimum 44x44 touch target required by
/// UI_UX_DESIGN_BRIEF_LAKOO_v2.0.md SS25 and shows its own loading state so
/// screens don't need ad hoc disabled/spinner logic per call site.
class LakooButton extends StatelessWidget {
  const LakooButton({
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        child: isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.white),
              )
            : Text(label),
      ),
    );
  }
}
