import '../../../core/error/result.dart';
import 'auth_user.dart';
import 'registration_outcome.dart';

/// Authentication contract, per ARCHITECTURE_LAAQO_v2.0.md SS14.
///
/// Presentation/application code depends only on this interface, never on
/// Supabase (or any provider SDK) directly (ARCHITECTURE_LAAQO_v2.0.md SS16).
///
/// Google OAuth and WhatsApp OTP are part of the contract from Phase 1 so
/// call sites and UI states are stable, but their implementations land with
/// full provider integration in later phases
/// (PRD_LAAQO_v2.0.md SS32 Phase 0/5) -- calling them now returns a
/// [Result.failure], never a crash.
abstract interface class AuthRepository {
  /// Emits the current user whenever the session changes, and `null` when
  /// signed out. Used to drive router redirects and app-level auth state.
  Stream<AuthUser?> authStateChanges();

  Future<AuthUser?> currentUser();

  Future<Result<AuthUser>> signInWithEmail(
      {required String email, required String password});

  Future<Result<RegistrationOutcome>> register({
    required String email,
    required String password,
    required String fullName,
  });

  /// Re-sends the sign-up confirmation email (PROMPT_02 "Verify Email" step).
  /// Only meaningful while the account is still unconfirmed.
  Future<Result<void>> resendVerificationEmail({required String email});

  Future<Result<AuthUser>> signInWithGoogle();

  Future<Result<String>> requestWhatsAppOtp({required String phone});

  Future<Result<AuthUser>> verifyWhatsAppOtp(
      {required String verificationId, required String otp});

  Future<void> signOut();
}
