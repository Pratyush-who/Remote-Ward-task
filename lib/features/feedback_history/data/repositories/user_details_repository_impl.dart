import '../../../../services/database/database_exception.dart';
import '../../../../services/database/database_service.dart';
import '../../domain/entities/user_details.dart';
import '../../domain/repositories/user_details_repository.dart';

class UserDetailsRepositoryImpl implements UserDetailsRepository {
  UserDetailsRepositoryImpl(this._db);

  final DatabaseService _db;

  Future<T> _guard<T>(String what, Future<T> Function() action) async {
    try {
      return await action();
    } on DatabaseException {
      rethrow;
    } catch (e) {
      throw DatabaseException('Failed to $what.', e);
    }
  }

  @override
  Future<void> save(UserDetails details) => _guard(
      'save user details', () => _db.userDetailsBox.put(details.id, details));

  @override
  Future<UserDetails?> getById(String id) =>
      _guard('load user details', () async => _db.userDetailsBox.get(id));

  @override
  Future<List<UserDetails>> getAll() => _guard(
      'load user details', () async => _db.userDetailsBox.values.toList());

  @override
  Future<void> delete(String id) =>
      _guard('delete user details', () => _db.userDetailsBox.delete(id));
}
