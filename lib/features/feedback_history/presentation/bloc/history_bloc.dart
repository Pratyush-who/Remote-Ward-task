import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/feedback.dart';
import '../../domain/repositories/feedback_repository.dart';

sealed class HistoryEvent extends Equatable {
  const HistoryEvent();
  @override
  List<Object?> get props => [];
}

class HistoryStarted extends HistoryEvent {
  const HistoryStarted();
}

class HistoryRefreshed extends HistoryEvent {
  const HistoryRefreshed();
}

enum HistoryStatus { loading, loaded, failure }

class HistoryState extends Equatable {
  const HistoryState({
    this.status = HistoryStatus.loading,
    this.items = const [],
  });
  final HistoryStatus status;
  final List<Feedback> items;
  @override
  List<Object?> get props => [status, items];
}

class HistoryBloc extends Bloc<HistoryEvent, HistoryState> {
  HistoryBloc(this._repository) : super(const HistoryState()) {
    on<HistoryStarted>(_onStarted);
    on<HistoryRefreshed>(_load);
  }

  final FeedbackRepository _repository;
  StreamSubscription<void>? _sub;

  Future<void> _onStarted(
      HistoryStarted e, Emitter<HistoryState> emit) async {
    // Reload whenever the box changes so new submissions appear immediately.
    _sub ??= _repository.changes.listen((_) => add(const HistoryRefreshed()));
    await _load(const HistoryRefreshed(), emit);
  }

  Future<void> _load(HistoryRefreshed e, Emitter<HistoryState> emit) async {
    try {
      emit(HistoryState(
          status: HistoryStatus.loaded, items: await _repository.getAll()));
    } catch (_) {
      emit(const HistoryState(status: HistoryStatus.failure));
    }
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
