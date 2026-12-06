import '../entities/user_details.dart';

abstract interface class UserDetailsRepository {
  Future<void> save(UserDetails details);
  Future<UserDetails?> getById(String id);
  Future<List<UserDetails>> getAll();
  Future<void> delete(String id);
}
