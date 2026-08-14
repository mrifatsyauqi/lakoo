import 'package:flutter/material.dart';

import '../../../core/design_system/tokens/spacing_tokens.dart';
import '../../../core/design_system/tokens/typography_tokens.dart';

/// Covers screens 04 "WhatsApp Login" and 05 "OTP" (PROMPT_02 SS18) for
/// providers staged in Phase 1 ([AuthRepository.signInWithGoogle],
/// [AuthRepository.requestWhatsAppOtp]) but not yet backed by a real
/// provider integration.
///
/// Per PROMPT_02 SS16: never fake success here -- this screen only ever
/// explains the provider is not yet available and lets the merchant go
/// back, it never creates a session.
class ProviderUnavailablePage extends StatelessWidget {
  const ProviderUnavailablePage({required this.providerLabel, super.key});

  final String providerLabel;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(LakooSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Masuk dengan $providerLabel belum tersedia',
                  style: LakooTypography.heading2, textAlign: TextAlign.center),
              const SizedBox(height: LakooSpacing.xs),
              const Text(
                'Fitur ini sedang disiapkan. Gunakan email dan kata sandi untuk saat ini.',
                style: LakooTypography.bodySecondary,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
