import '../../../services/database/database_service.dart';
import '../domain/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._db);

  final DatabaseService _db;
  static const _key = 'auth_email';

  @override
  Future<String?> restoreSession() async => _db.sessionBox.get(_key) as String?;

  @override
  Future<void> saveSession(String email) => _db.sessionBox.put(_key, email);

  @override
  Future<void> clearSession() => _db.sessionBox.delete(_key);
}
