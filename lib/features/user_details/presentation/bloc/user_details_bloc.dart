import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/validators.dart';
import '../../../feedback_flow/feedback_flow_cubit.dart';

enum UserField { name, email, phone }

sealed class UserDetailsEvent extends Equatable {
  const UserDetailsEvent();
  @override
  List<Object?> get props => [];
}

class UserDetailsChanged extends UserDetailsEvent {
  const UserDetailsChanged(this.field, this.value);
  final UserField field;
  final String value;
  @override
  List<Object?> get props => [field, value];
}

/// Fired when a field loses focus, so errors appear after the user leaves it.
class UserDetailsBlurred extends UserDetailsEvent {
  const UserDetailsBlurred(this.field);
  final UserField field;
  @override
  List<Object?> get props => [field];
}

class UserDetailsSubmitted extends UserDetailsEvent {
  const UserDetailsSubmitted();
}

enum UserDetailsStatus { editing, valid }

class UserDetailsState extends Equatable {
  const UserDetailsState({
    this.name = '',
    this.email = '',
    this.phone = '',
    this.touched = const {},
    this.status = UserDetailsStatus.editing,
  });

  final String name;
  final String email;
  final String phone;
  final Set<UserField> touched;
  final UserDetailsStatus status;

  String? get _nameErr => Validators.fullName(name);
  String? get _emailErr => Validators.email(email);
  String? get _phoneErr => Validators.phone(phone);

  String? get nameError => touched.contains(UserField.name) ? _nameErr : null;
  String? get emailError =>
      touched.contains(UserField.email) ? _emailErr : null;
  String? get phoneError =>
      touched.contains(UserField.phone) ? _phoneErr : null;

  bool get isValid => _nameErr == null && _emailErr == null && _phoneErr == null;

  UserDetailsState copyWith({
    String? name,
    String? email,
    String? phone,
    Set<UserField>? touched,
    UserDetailsStatus? status,
  }) =>
      UserDetailsState(
        name: name ?? this.name,
        email: email ?? this.email,
        phone: phone ?? this.phone,
        touched: touched ?? this.touched,
        status: status ?? this.status,
      );

  @override
  List<Object?> get props => [name, email, phone, touched, status];
}

class UserDetailsBloc extends Bloc<UserDetailsEvent, UserDetailsState> {
  UserDetailsBloc(this._flow)
      : super(UserDetailsState(
          name: _flow.state.name,
          email: _flow.state.email,
          phone: _flow.state.phone,
        )) {
    on<UserDetailsChanged>(_onChanged);
    on<UserDetailsBlurred>(_onBlurred);
    on<UserDetailsSubmitted>(_onSubmitted);
  }

  final FeedbackFlowCubit _flow;

  void _onChanged(UserDetailsChanged e, Emitter<UserDetailsState> emit) {
    emit(switch (e.field) {
      UserField.name => state.copyWith(name: e.value),
      UserField.email => state.copyWith(email: e.value),
      UserField.phone => state.copyWith(phone: e.value),
    }.copyWith(status: UserDetailsStatus.editing));
  }

  void _onBlurred(UserDetailsBlurred e, Emitter<UserDetailsState> emit) {
    // Only flag a field after the user has typed something, so tabbing
    // through an untouched form doesn't flash errors.
    final value = switch (e.field) {
      UserField.name => state.name,
      UserField.email => state.email,
      UserField.phone => state.phone,
    };
    if (value.isEmpty) return;
    emit(state.copyWith(touched: {...state.touched, e.field}));
  }

  void _onSubmitted(UserDetailsSubmitted e, Emitter<UserDetailsState> emit) {
    final touched = {...UserField.values};
    if (!state.isValid) {
      emit(state.copyWith(touched: touched, status: UserDetailsStatus.editing));
      return;
    }
    _flow.saveUserDetails(
      name: state.name.trim(),
      email: state.email.trim(),
      phone: state.phone.trim(),
    );
    emit(state.copyWith(touched: touched, status: UserDetailsStatus.valid));
  }
}
