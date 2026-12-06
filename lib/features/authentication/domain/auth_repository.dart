abstract interface class AuthRepository {
  /// Email of the persisted session, or null when logged out.
  Future<String?> restoreSession();
  Future<void> saveSession(String email);
  Future<void> clearSession();
}
