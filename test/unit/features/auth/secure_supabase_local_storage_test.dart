import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lakoo/features/auth/data/secure_supabase_local_storage.dart';
import 'package:mocktail/mocktail.dart';

class _MockFlutterSecureStorage extends Mock implements FlutterSecureStorage {}

void main() {
  // SECURITY_LAKOO_v2.0.md SS24: the Supabase session (access/refresh
  // token) must go through platform secure storage, never
  // supabase_flutter's default plain SharedPreferences-backed storage.
  group('SecureSupabaseLocalStorage', () {
    late _MockFlutterSecureStorage storage;
    late SecureSupabaseLocalStorage localStorage;

    setUp(() {
      storage = _MockFlutterSecureStorage();
      localStorage = SecureSupabaseLocalStorage(storage: storage);
    });

    test(
        'should persist the session string through secure storage, not a plain store',
        () async {
      when(() =>
              storage.write(key: any(named: 'key'), value: any(named: 'value')))
          .thenAnswer((_) async {});

      await localStorage.persistSession('{"access_token":"abc"}');

      verify(() => storage.write(
            key: any(named: 'key'),
            value: '{"access_token":"abc"}',
          )).called(1);
    });

    test('accessToken should read through secure storage', () async {
      when(() => storage.read(key: any(named: 'key')))
          .thenAnswer((_) async => 'stored-session');

      final result = await localStorage.accessToken();

      expect(result, 'stored-session');
    });

    test('hasAccessToken should be false when nothing is stored', () async {
      when(() => storage.read(key: any(named: 'key')))
          .thenAnswer((_) async => null);

      expect(await localStorage.hasAccessToken(), isFalse);
    });

    test('removePersistedSession should delete the stored session', () async {
      when(() => storage.delete(key: any(named: 'key')))
          .thenAnswer((_) async {});

      await localStorage.removePersistedSession();

      verify(() => storage.delete(key: any(named: 'key'))).called(1);
    });
  });
}
