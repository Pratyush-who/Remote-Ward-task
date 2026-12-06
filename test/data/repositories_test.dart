import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:remoteward/features/authentication/data/auth_repository_impl.dart';
import 'package:remoteward/features/feedback_history/data/repositories/feedback_repository_impl.dart';
import 'package:remoteward/features/feedback_history/data/repositories/user_details_repository_impl.dart';
import 'package:remoteward/services/database/database_exception.dart';
import 'package:remoteward/services/database/database_service.dart';

import '../helpers.dart';

void main() {
  late Directory dir;
  late DatabaseService db;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('fh_test_');
    db = DatabaseService();
    await db.init(path: dir.path);
  });

  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  test('feedback CRUD, newest first, idempotent add', () async {
    final repo = FeedbackRepositoryImpl(db);
    final a = sampleFeedback(id: 'a', at: DateTime(2026, 1, 1));
    final b = sampleFeedback(id: 'b', at: DateTime(2026, 2, 1), media: ['/x.png']);
    await repo.add(a);
    await repo.add(b);
    await repo.add(b); // duplicate submit
    final all = await repo.getAll();
    expect(all.map((f) => f.id), ['b', 'a']);
    expect(all.first.mediaPaths, ['/x.png']);
    expect(await repo.getById('a'), a);

    await repo.update(a.copyWith(bugDescription: 'changed'));
    expect((await repo.getById('a'))!.bugDescription, 'changed');

    await repo.delete('a');
    expect(await repo.getById('a'), isNull);
    await repo.clear();
    expect(await repo.getAll(), isEmpty);
  });

  test('data persists across reopening the database', () async {
    await FeedbackRepositoryImpl(db).add(sampleFeedback(id: 'keep'));
    await AuthRepositoryImpl(db).saveSession('test@gmail.com');
    await db.close();

    db = DatabaseService();
    await db.init(path: dir.path);
    final f = await FeedbackRepositoryImpl(db).getById('keep');
    expect(f?.userDetails.name, 'Jane Cooper');
    expect(await AuthRepositoryImpl(db).restoreSession(), 'test@gmail.com');
  });

  test('user details repository CRUD', () async {
    final repo = UserDetailsRepositoryImpl(db);
    final u = sampleFeedback().userDetails;
    await repo.save(u);
    expect(await repo.getById(u.id), u);
    expect(await repo.getAll(), [u]);
    await repo.delete(u.id);
    expect(await repo.getAll(), isEmpty);
  });

  test('using an uninitialised database throws DatabaseException', () {
    expect(() => DatabaseService().feedbackBox,
        throwsA(isA<DatabaseException>()));
  });
}
