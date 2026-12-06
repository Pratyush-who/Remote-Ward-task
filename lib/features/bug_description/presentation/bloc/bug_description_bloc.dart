import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../feedback_flow/feedback_flow_cubit.dart';

sealed class BugDescriptionEvent extends Equatable {
  const BugDescriptionEvent();
  @override
  List<Object?> get props => [];
}

class BugDescriptionChanged extends BugDescriptionEvent {
  const BugDescriptionChanged(this.text);
  final String text;
  @override
  List<Object?> get props => [text];
}

class BugDescriptionSubmitted extends BugDescriptionEvent {
  const BugDescriptionSubmitted();
}

class BugDescriptionState extends Equatable {
  const BugDescriptionState({
    this.text = '',
    this.showError = false,
    this.proceed = false,
  });

  final String text;
  final bool showError;

  /// True once validation passed and the screen may navigate forward.
  final bool proceed;

  bool get isValid => text.trim().isNotEmpty;
  int get length => text.length;
  int get maxLength => AppConstants.maxBugDescriptionLength;
  String? get error =>
      showError && !isValid ? 'Please describe the issue to continue' : null;

  @override
  List<Object?> get props => [text, showError, proceed];
}

class BugDescriptionBloc
    extends Bloc<BugDescriptionEvent, BugDescriptionState> {
  BugDescriptionBloc(this._flow)
      : super(BugDescriptionState(text: _flow.state.bugDescription)) {
    on<BugDescriptionChanged>((e, emit) {
      final text = e.text.length > AppConstants.maxBugDescriptionLength
          ? e.text.substring(0, AppConstants.maxBugDescriptionLength)
          : e.text;
      // Persist as the user types so going Back never loses progress.
      _flow.saveBugDescription(text);
      emit(BugDescriptionState(text: text, showError: state.showError));
    });
    on<BugDescriptionSubmitted>((e, emit) {
      if (!state.isValid) {
        emit(BugDescriptionState(text: state.text, showError: true));
        return;
      }
      _flow.saveBugDescription(state.text.trim());
      emit(BugDescriptionState(text: state.text, proceed: true));
    });
  }

  final FeedbackFlowCubit _flow;
}
