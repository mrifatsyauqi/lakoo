import 'package:equatable/equatable.dart';

import 'auth_user.dart';

/// Result of a successful `register()` call.
///
/// A successful Supabase sign-up does not always establish a session --
/// with email confirmation enabled (`mailer_autoconfirm = false`), the
/// caller must check [emailConfirmationRequired] and route the user to
/// "verify email" instead of relying on the session-driven router redirect,
/// which only fires once a real session exists. Deliberately does not carry
/// the session/access token -- the UI only ever needs to know whether one
/// exists, never its value.
class RegistrationOutcome extends Equatable {
  const RegistrationOutcome({
    required this.user,
    required this.emailConfirmationRequired,
  });

  final AuthUser user;
  final bool emailConfirmationRequired;

  @override
  List<Object?> get props => [user, emailConfirmationRequired];
}
