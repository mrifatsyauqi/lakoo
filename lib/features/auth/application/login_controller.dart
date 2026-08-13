import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/view_state.dart';
import '../domain/auth_user.dart';
import 'auth_providers.dart';

/// Owns the login form's submission state (idle/loading/error/success) --
/// intentionally separate from [authStateProvider], which owns the
/// session-level truth (DEVELOPMENT_RULES_LAKOO_v2.0.md SS9).
class LoginController extends Notifier<ViewState<AuthUser>> {
  @override
  ViewState<AuthUser> build() => const ViewState.initial();

  Future<void> submit({required String email, required String password}) async {
    state = const ViewState.loading();
    final repository = ref.read(authRepositoryProvider);
    final result =
        await repository.signInWithEmail(email: email, password: password);
    state = result.fold(ViewState.success, ViewState.error);
  }
}

final loginControllerProvider =
    NotifierProvider<LoginController, ViewState<AuthUser>>(
  LoginController.new,
);
