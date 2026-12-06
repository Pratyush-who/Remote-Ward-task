import '../entities/feedback.dart';

abstract interface class FeedbackRepository {
  Future<void> add(Feedback feedback);
  Future<Feedback?> getById(String id);

  /// Newest first.
  Future<List<Feedback>> getAll();
  Future<void> update(Feedback feedback);
  Future<void> delete(String id);
  Future<void> clear();

  /// Emits whenever stored feedback changes, so history refreshes instantly.
  Stream<void> get changes;
}
