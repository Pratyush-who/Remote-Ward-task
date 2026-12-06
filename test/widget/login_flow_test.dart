import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remoteward/core/di/injection.dart';
import 'package:remoteward/main.dart';

void main() {
  late Directory dir;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('fh_widget_');
  });

  testWidgets('login rejects bad credentials, accepts valid ones', (t) async {
    await t.runAsync(() => configureDependencies(hivePath: dir.path));
    await t.pumpWidget(const FeedbackHubApp());
    await t.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);

    // Empty submit -> validation errors
    await t.tap(find.text('Sign in'));
    await t.pump();
    expect(find.text('Email is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);

    // Wrong password
    await t.enterText(find.byType(TextField).at(0), 'test@gmail.com');
    await t.enterText(find.byType(TextField).at(1), 'wrong');
    await t.tap(find.text('Sign in'));
    await t.pump(const Duration(seconds: 1));
    await t.pumpAndSettle();
    expect(find.text('Incorrect email or password.'), findsOneWidget);

    // Correct password -> User Details
    await t.enterText(find.byType(TextField).at(1), 'test@123');
    await t.tap(find.text('Sign in'));
    await t.pump(const Duration(milliseconds: 800)); // fake login delay
    // Hive performs real file I/O, so let real time pass.
    await t.runAsync(() => Future<void>.delayed(const Duration(seconds: 1)));
    await t.pump();
    await t.pumpAndSettle();
    expect(find.text('Who is sharing feedback?'), findsOneWidget);

    // Continue with empty form shows validation
    await t.tap(find.text('Continue'));
    await t.pump();
    expect(find.text('Full name is required'), findsOneWidget);

    await t.runAsync(() => getIt.reset());
  });
}
