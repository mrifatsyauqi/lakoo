import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

import '../error/app_error.dart';

/// Maps Supabase/PostgREST exceptions to the shared [AppError] taxonomy, so
/// Phase 2 data-layer repositories share one error-mapping policy instead of
/// each re-implementing it (mirrors `ApiClient._mapError` for the REST path,
/// ARCHITECTURE_LAKOO_v2.0.md SS44).
AppError mapSupabaseError(Object error, {String? fallbackMessage}) {
  final fallback = fallbackMessage ?? 'Terjadi kesalahan. Coba lagi.';

  if (error is supabase.AuthException) {
    return AuthenticationError(error.message, cause: error);
  }

  if (error is supabase.PostgrestException) {
    switch (error.code) {
      case '23505': // unique_violation
        return ConflictError('Data sudah digunakan.', cause: error);
      case '28000': // invalid_authorization_specification
        return AuthenticationError('Sesi berakhir. Silakan masuk kembali.',
            cause: error);
      case '42501': // insufficient_privilege (RLS denial)
        return AuthorizationError('Anda tidak memiliki akses untuk aksi ini.',
            cause: error);
      case 'PGRST116': // no rows found for a single-row query
        return NotFoundError('Data tidak ditemukan.', cause: error);
    }
    if (error.message.startsWith('CONFLICT')) {
      return ConflictError('Data sudah digunakan.', cause: error);
    }
    return UnknownError(fallback, cause: error);
  }

  return NetworkError('Tidak dapat terhubung ke server. Coba lagi.',
      cause: error);
}
