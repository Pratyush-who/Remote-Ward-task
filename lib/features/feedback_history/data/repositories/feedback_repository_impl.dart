import 'package:hive/hive.dart';

import '../../../../services/database/database_exception.dart';
import '../../../../services/database/database_service.dart';
import '../../domain/entities/feedback.dart';
import '../../domain/repositories/feedback_repository.dart';

class FeedbackRepositoryImpl implements FeedbackRepository {
  FeedbackRepositoryImpl(this._db);

  final DatabaseService _db;

  Box<Feedback> get _box => _db.feedbackBox;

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
  Future<void> add(Feedback feedback) => _guard('save feedback', () async {
        // Idempotent: a retried submit with the same UUID never duplicates.
        if (_box.containsKey(feedback.id)) return;
        await _box.put(feedback.id, feedback);
      });

  @override
  Future<Feedback?> getById(String id) =>
      _guard('load feedback', () async => _box.get(id));

  @override
  Future<List<Feedback>> getAll() => _guard('load feedback', () async {
        final list = _box.values.toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return list;
      });

  @override
  Future<void> update(Feedback feedback) =>
      _guard('update feedback', () => _box.put(feedback.id, feedback));

  @override
  Future<void> delete(String id) =>
      _guard('delete feedback', () => _box.delete(id));

  @override
  Future<void> clear() => _guard('clear feedback', () async {
        await _box.clear();
      });

  @override
  Stream<void> get changes => _box.watch().map((_) {});
}
