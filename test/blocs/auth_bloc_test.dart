import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remoteward/features/authentication/domain/auth_repository.dart';
import 'package:remoteward/features/authentication/presentation/bloc/auth_bloc.dart';

class MockAuthRepo extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepo repo;
  setUp(() {
    repo = MockAuthRepo();
    when(() => repo.saveSession(any())).thenAnswer((_) async {});
    when(() => repo.clearSession()).thenAnswer((_) async {});
  });

  blocTest<AuthBloc, AuthState>(
    'restores persisted session',
    setUp: () => when(() => repo.restoreSession())
        .thenAnswer((_) async => 'test@gmail.com'),
    build: () => AuthBloc(repo),
    act: (b) => b.add(const AuthStarted()),
    expect: () => [
      const AuthState(
          status: AuthStatus.authenticated, email: 'test@gmail.com'),
    ],
  );

  blocTest<AuthBloc, AuthState>(
    'no session -> unauthenticated',
    setUp: () => when(() => repo.restoreSession()).thenAnswer((_) async => null),
    build: () => AuthBloc(repo),
    act: (b) => b.add(const AuthStarted()),
    expect: () => [const AuthState(status: AuthStatus.unauthenticated)],
  );

  blocTest<AuthBloc, AuthState>(
    'empty fields produce field errors',
    build: () => AuthBloc(repo),
    act: (b) => b.add(const AuthLoginSubmitted(email: '', password: '')),
    expect: () => [
      const AuthState(
        status: AuthStatus.failure,
        emailError: 'Email is required',
        passwordError: 'Password is required',
      ),
    ],
  );

  blocTest<AuthBloc, AuthState>(
    'wrong credentials fail and do not persist',
    build: () => AuthBloc(repo),
    act: (b) => b.add(
        const AuthLoginSubmitted(email: 'test@gmail.com', password: 'bad')),
    wait: const Duration(seconds: 1),
    expect: () => [
      const AuthState(status: AuthStatus.loading),
      const AuthState(
          status: AuthStatus.failure,
          formError: 'Incorrect email or password.'),
    ],
    verify: (_) => verifyNever(() => repo.saveSession(any())),
  );

  blocTest<AuthBloc, AuthState>(
    'correct credentials authenticate and persist the session',
    build: () => AuthBloc(repo),
    act: (b) => b.add(const AuthLoginSubmitted(
        email: ' Test@Gmail.com ', password: 'test@123')),
    wait: const Duration(seconds: 1),
    expect: () => [
      const AuthState(status: AuthStatus.loading),
      const AuthState(
          status: AuthStatus.authenticated, email: 'test@gmail.com'),
    ],
    verify: (_) => verify(() => repo.saveSession('test@gmail.com')).called(1),
  );

  blocTest<AuthBloc, AuthState>(
    'logout clears the session',
    build: () => AuthBloc(repo),
    act: (b) => b.add(const AuthLogoutRequested()),
    expect: () => [const AuthState(status: AuthStatus.unauthenticated)],
    verify: (_) => verify(() => repo.clearSession()).called(1),
  );
}
