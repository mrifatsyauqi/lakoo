/// Storage contract for sensitive session data (access/refresh tokens).
///
/// SECURITY_LAQOO_v2.0.md SS6/SS24: tokens must never be persisted in
/// ordinary preferences, logs, or analytics -- only platform secure storage.
/// Domain/application code depends on this interface, not on a concrete
/// storage package, so it can be swapped or mocked in tests
/// (ARCHITECTURE_LAQOO_v2.0.md SS17).
abstract interface class TokenStorage {
  Future<void> saveAccessToken(String token);

  Future<String?> readAccessToken();

  Future<void> saveRefreshToken(String token);

  Future<String?> readRefreshToken();

  /// Clears all stored session tokens, e.g. on sign-out.
  Future<void> clear();
}
