import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/view_state.dart';
import '../domain/registration_outcome.dart';
import 'auth_providers.dart';

/// Owns the registration form's submission state, mirroring
/// [LoginController]'s separation from [authStateProvider].
///
/// `ViewSuccess` carries a [RegistrationOutcome] rather than a bare
/// `AuthUser` so the page can tell a real sign-in (session-driven router
/// redirect already handles it) apart from a sign-up pending email
/// confirmation (no session yet -- the page must route to Verify Email
/// itself).
class RegisterController extends Notifier<ViewState<RegistrationOutcome>> {
  @override
  ViewState<RegistrationOutcome> build() => const ViewState.initial();

  Future<void> submit({
    required String email,
    required String password,
    required String fullName,
  }) async {
    state = const ViewState.loading();
    final repository = ref.read(authRepositoryProvider);
    final result = await repository.register(
      email: email,
      password: password,
      fullName: fullName,
    );
    state = result.fold(ViewState.success, ViewState.error);
  }
}

final registerControllerProvider =
    NotifierProvider<RegisterController, ViewState<RegistrationOutcome>>(
  RegisterController.new,
);
