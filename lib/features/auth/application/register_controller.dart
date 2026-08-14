import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/view_state.dart';
import '../domain/auth_user.dart';
import 'auth_providers.dart';

/// Owns the registration form's submission state, mirroring
/// [LoginController]'s separation from [authStateProvider].
class RegisterController extends Notifier<ViewState<AuthUser>> {
  @override
  ViewState<AuthUser> build() => const ViewState.initial();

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
    NotifierProvider<RegisterController, ViewState<AuthUser>>(
  RegisterController.new,
);
