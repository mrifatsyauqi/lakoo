import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _sessionKey = 'laqoo.auth.supabase_session';

/// Persists the Supabase session (which embeds the access/refresh token) in
/// platform secure storage instead of `supabase_flutter`'s default
/// `SharedPreferencesLocalStorage`, which stores it in plain
/// SharedPreferences/NSUserDefaults.
///
/// SECURITY_LAQOO_v2.0.md SS24: "Use platform secure storage for sensitive
/// session tokens. Do not store them in ordinary preferences, logs, or
/// analytics." Session tokens are exactly this kind of sensitive data.
class SecureSupabaseLocalStorage extends LocalStorage {
  SecureSupabaseLocalStorage({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
            );

  final FlutterSecureStorage _storage;

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> hasAccessToken() async {
    return (await _storage.read(key: _sessionKey)) != null;
  }

  @override
  Future<String?> accessToken() {
    return _storage.read(key: _sessionKey);
  }

  @override
  Future<void> removePersistedSession() {
    return _storage.delete(key: _sessionKey);
  }

  @override
  Future<void> persistSession(String persistSessionString) {
    return _storage.write(key: _sessionKey, value: persistSessionString);
  }
}
