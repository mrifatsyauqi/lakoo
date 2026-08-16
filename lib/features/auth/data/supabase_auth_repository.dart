import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

import '../../../core/error/app_error.dart';
import '../../../core/error/result.dart';
import '../../../core/storage/token_storage.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_user.dart';
import '../domain/registration_outcome.dart';

/// [AuthRepository] backed by Supabase Auth (PRD_LAAQO_v2.0.md SS28).
///
/// Email/password is fully implemented. Google OAuth and WhatsApp OTP are
/// staged for later phases -- see the interface doc comment.
///
/// Also keeps [TokenStorage] in sync with the Supabase session so
/// [ApiClient] (core/networking) -- which is provider-agnostic and must not
/// depend on Supabase directly -- always has a current bearer token for
/// calls to the Laaqo API (API_SPEC_LAAQO_v2.0.md SS5).
class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository({
    required TokenStorage tokenStorage,
    supabase.SupabaseClient? client,
  })  : _tokenStorage = tokenStorage,
        _client = client ?? supabase.Supabase.instance.client;

  final supabase.SupabaseClient _client;
  final TokenStorage _tokenStorage;

  @override
  Stream<AuthUser?> authStateChanges() {
    return _client.auth.onAuthStateChange
        .map((state) => _toAuthUser(state.session?.user));
  }

  @override
  Future<AuthUser?> currentUser() async {
    return _toAuthUser(_client.auth.currentUser);
  }

  @override
  Future<Result<AuthUser>> signInWithEmail(
      {required String email, required String password}) async {
    try {
      final response = await _client.auth
          .signInWithPassword(email: email, password: password);
      final user = _toAuthUser(response.user);
      if (user == null) {
        return const Result.failure(AuthenticationError(
            'Login gagal. Periksa kembali email dan kata sandi.'));
      }
      await _syncTokens(response.session);
      return Result.success(user);
    } on supabase.AuthException catch (e) {
      return Result.failure(
          AuthenticationError(_friendlyAuthMessage(e), cause: e));
    } catch (e) {
      return Result.failure(NetworkError(
          'Tidak dapat terhubung ke server. Coba lagi.',
          cause: e));
    }
  }

  @override
  Future<Result<RegistrationOutcome>> register({
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: email,
        password: password,
        data: {'full_name': fullName},
      );
      final user = _toAuthUser(response.user);
      if (user == null) {
        return const Result.failure(
            AuthenticationError('Registrasi gagal. Coba lagi.'));
      }
      await _syncTokens(response.session);
      return Result.success(RegistrationOutcome(
        user: user,
        emailConfirmationRequired: response.session == null,
      ));
    } on supabase.AuthException catch (e) {
      return Result.failure(ValidationError(_friendlyAuthMessage(e), cause: e));
    } catch (e) {
      return Result.failure(NetworkError(
          'Tidak dapat terhubung ke server. Coba lagi.',
          cause: e));
    }
  }

  @override
  Future<Result<void>> resendVerificationEmail({required String email}) async {
    try {
      await _client.auth.resend(type: supabase.OtpType.signup, email: email);
      return const Result.success(null);
    } on supabase.AuthException catch (e) {
      if (_isRateLimited(e)) {
        return const Result.failure(RateLimitError(
            'Terlalu banyak permintaan. Silakan tunggu beberapa saat '
            'sebelum meminta email baru.'));
      }
      return Result.failure(ValidationError(_friendlyAuthMessage(e), cause: e));
    } catch (e) {
      return Result.failure(NetworkError(
          'Tidak dapat mengirim ulang email. Silakan coba lagi.',
          cause: e));
    }
  }

  /// Supabase's documented rate-limit error code for OTP/email sends is
  /// `over_email_send_rate_limit`, returned with HTTP 429 -- never surface
  /// its raw message (SECURITY_LAAQO_v2.0.md SS12), map it to a clear
  /// Indonesian explanation instead.
  bool _isRateLimited(supabase.AuthException e) {
    return e.statusCode == '429' || (e.code?.contains('rate_limit') ?? false);
  }

  @override
  Future<Result<AuthUser>> signInWithGoogle() async {
    // Staged for a later phase (PRD_LAAQO_v2.0.md SS5.2, SS32) -- requires
    // OAuth state/nonce validation wiring, not part of Phase 1 foundation.
    return const Result.failure(
        ProviderError('Login Google belum tersedia pada fase ini.'));
  }

  @override
  Future<Result<String>> requestWhatsAppOtp({required String phone}) async {
    // Staged for the WhatsApp integration phase (PRD_LAAQO_v2.0.md SS32
    // Phase 5) -- requires a WhatsApp provider adapter not yet implemented.
    return const Result.failure(
        ProviderError('Login WhatsApp OTP belum tersedia pada fase ini.'));
  }

  @override
  Future<Result<AuthUser>> verifyWhatsAppOtp(
      {required String verificationId, required String otp}) async {
    return const Result.failure(
        ProviderError('Login WhatsApp OTP belum tersedia pada fase ini.'));
  }

  @override
  Future<void> signOut() async {
    await _client.auth.signOut();
    await _tokenStorage.clear();
  }

  Future<void> _syncTokens(supabase.Session? session) async {
    if (session == null) {
      await _tokenStorage.clear();
      return;
    }
    await _tokenStorage.saveAccessToken(session.accessToken);
    final refreshToken = session.refreshToken;
    if (refreshToken != null) {
      await _tokenStorage.saveRefreshToken(refreshToken);
    }
  }

  AuthUser? _toAuthUser(supabase.User? user) {
    if (user == null) return null;
    return AuthUser(
      id: user.id,
      email: user.email,
      phone: user.phone,
      fullName: user.userMetadata?['full_name'] as String?,
    );
  }

  String _friendlyAuthMessage(supabase.AuthException e) {
    // Supabase messages are already reasonably user-safe, but never surface
    // raw technical detail beyond the message (SECURITY_LAAQO_v2.0.md SS12).
    return e.message;
  }
}
