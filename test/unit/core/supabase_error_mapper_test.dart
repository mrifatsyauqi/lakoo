import 'package:flutter_test/flutter_test.dart';
import 'package:laaqo/core/error/app_error.dart';
import 'package:laaqo/core/networking/supabase_error_mapper.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

void main() {
  group('mapSupabaseError', () {
    test(
        '42501 (insufficient_privilege / RLS or missing GRANT denial) should '
        'map to AuthorizationError, not any other error type', () {
      const exception = supabase.PostgrestException(
        message: 'permission denied for table theme_presets',
        code: '42501',
      );

      final error = mapSupabaseError(exception);

      expect(error, isA<AuthorizationError>());
      expect(error.message, 'Anda tidak memiliki akses untuk aksi ini.');
      // The raw Postgres message must never reach the UI.
      expect(error.message, isNot(contains('permission denied')));
    });

    test('23505 (unique_violation) should map to ConflictError, not '
        'AuthorizationError', () {
      const exception = supabase.PostgrestException(
        message: 'duplicate key value violates unique constraint',
        code: '23505',
      );

      final error = mapSupabaseError(exception);

      expect(error, isA<ConflictError>());
      expect(error, isNot(isA<AuthorizationError>()));
    });

    test('28000 (invalid_authorization_specification) should map to '
        'AuthenticationError, not AuthorizationError', () {
      const exception = supabase.PostgrestException(
        message: 'JWT expired',
        code: '28000',
      );

      final error = mapSupabaseError(exception);

      expect(error, isA<AuthenticationError>());
      expect(error, isNot(isA<AuthorizationError>()));
    });

    test('PGRST116 (no rows for a single-row query) should map to '
        'NotFoundError, not AuthorizationError', () {
      const exception = supabase.PostgrestException(
        message: 'JSON object requested, multiple (or no) rows returned',
        code: 'PGRST116',
      );

      final error = mapSupabaseError(exception);

      expect(error, isA<NotFoundError>());
      expect(error, isNot(isA<AuthorizationError>()));
    });

    test('an unrecognized Postgrest error code should map to UnknownError, '
        'not AuthorizationError', () {
      const exception = supabase.PostgrestException(
        message: 'something else entirely',
        code: '99999',
      );

      final error = mapSupabaseError(exception);

      expect(error, isA<UnknownError>());
      expect(error, isNot(isA<AuthorizationError>()));
    });

    test('a plain AuthException should map to AuthenticationError', () {
      const exception = supabase.AuthException('invalid_grant');

      final error = mapSupabaseError(exception);

      expect(error, isA<AuthenticationError>());
    });

    test('a non-Supabase error (e.g. a network failure) should map to '
        'NetworkError', () {
      final error = mapSupabaseError(Exception('Connection refused'));

      expect(error, isA<NetworkError>());
    });
  });
}
