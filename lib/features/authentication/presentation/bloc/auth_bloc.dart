import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/validators.dart';
import '../../domain/auth_repository.dart';

// ── Events ──────────────────────────────────────────────────────────────────
sealed class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

/// Restores a persisted session on app launch.
class AuthStarted extends AuthEvent {
  const AuthStarted();
}

class AuthLoginSubmitted extends AuthEvent {
  const AuthLoginSubmitted({required this.email, required this.password});
  final String email;
  final String password;
  @override
  List<Object?> get props => [email, password];
}

class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

/// Clears field/form errors while the user edits.
class AuthErrorsCleared extends AuthEvent {
  const AuthErrorsCleared();
}

// ── State ───────────────────────────────────────────────────────────────────
enum AuthStatus { unknown, unauthenticated, loading, authenticated, failure }

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.unknown,
    this.email,
    this.emailError,
    this.passwordError,
    this.formError,
  });

  final AuthStatus status;
  final String? email;
  final String? emailError;
  final String? passwordError;
  final String? formError;

  bool get isAuthenticated => status == AuthStatus.authenticated;

  @override
  List<Object?> get props =>
      [status, email, emailError, passwordError, formError];
}

// ── Bloc ────────────────────────────────────────────────────────────────────
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._repository) : super(const AuthState()) {
    on<AuthStarted>(_onStarted);
    on<AuthLoginSubmitted>(_onLoginSubmitted);
    on<AuthLogoutRequested>(_onLogout);
    on<AuthErrorsCleared>(_onErrorsCleared);
  }

  // Static, hardcoded credentials (no backend, by design).
  static const String validEmail = 'test@gmail.com';
  static const String validPassword = 'test@123';

  final AuthRepository _repository;

  Future<void> _onStarted(AuthStarted event, Emitter<AuthState> emit) async {
    try {
      final email = await _repository.restoreSession();
      emit(email == null
          ? const AuthState(status: AuthStatus.unauthenticated)
          : AuthState(status: AuthStatus.authenticated, email: email));
    } catch (_) {
      emit(const AuthState(status: AuthStatus.unauthenticated));
    }
  }

  Future<void> _onLoginSubmitted(
    AuthLoginSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    final email = event.email.trim();
    final password = event.password;

    final emailError = email.isEmpty
        ? 'Email is required'
        : Validators.email(email);
    final passwordError = password.isEmpty ? 'Password is required' : null;

    if (emailError != null || passwordError != null) {
      emit(AuthState(
        status: AuthStatus.failure,
        emailError: emailError,
        passwordError: passwordError,
      ));
      return;
    }

    emit(const AuthState(status: AuthStatus.loading));
    // Small delay so the loading state reads as intentional, not a flicker.
    await Future<void>.delayed(const Duration(milliseconds: 700));

    if (email.toLowerCase() == validEmail && password == validPassword) {
      try {
        await _repository.saveSession(validEmail);
        emit(const AuthState(
            status: AuthStatus.authenticated, email: validEmail));
      } catch (_) {
        emit(const AuthState(
          status: AuthStatus.failure,
          formError: 'Signed in, but your session could not be saved. '
              'Please try again.',
        ));
      }
    } else {
      emit(const AuthState(
        status: AuthStatus.failure,
        formError: 'Incorrect email or password.',
      ));
    }
  }

  Future<void> _onLogout(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _repository.clearSession();
    emit(const AuthState(status: AuthStatus.unauthenticated));
  }

  void _onErrorsCleared(AuthErrorsCleared event, Emitter<AuthState> emit) {
    if (state.status == AuthStatus.failure) {
      emit(const AuthState(status: AuthStatus.unauthenticated));
    }
  }
}
