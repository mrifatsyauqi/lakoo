import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/view_state.dart';
import 'auth_providers.dart';

/// Owns the Verify Email screen's "resend" submission state.
///
/// Deliberately separate from [RegisterController] -- resend is its own
/// network call with its own loading/error state, not a continuation of the
/// registration form (DEVELOPMENT_RULES_LAAQO_v2.0.md SS9).
class VerifyEmailController extends Notifier<ViewState<void>> {
  @override
  ViewState<void> build() => const ViewState.initial();

  Future<void> resend(String email) async {
    state = const ViewState.loading();
    final repository = ref.read(authRepositoryProvider);
    final result = await repository.resendVerificationEmail(email: email);
    state = result.fold(ViewState.success, ViewState.error);
  }
}

final verifyEmailControllerProvider =
    NotifierProvider<VerifyEmailController, ViewState<void>>(
  VerifyEmailController.new,
);
