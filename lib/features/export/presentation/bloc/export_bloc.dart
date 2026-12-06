import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../services/device/biometric_service.dart';
import '../../../../services/storage/export_storage_service.dart';
import '../../../authentication/domain/auth_repository.dart';
import '../../../feedback_history/domain/repositories/feedback_repository.dart';
import '../../data/csv_service.dart';

sealed class ExportEvent extends Equatable {
  const ExportEvent();
  @override
  List<Object?> get props => [];
}

class ExportStarted extends ExportEvent {
  const ExportStarted();
}

class ExportRequested extends ExportEvent {
  const ExportRequested();
}

class ExportShareRequested extends ExportEvent {
  const ExportShareRequested();
}

enum ExportStatus { idle, authenticating, generating, success, failure }

class ExportState extends Equatable {
  const ExportState({
    this.status = ExportStatus.idle,
    this.count = 0,
    this.message,
    this.location,
    this.filePath,
  });

  final ExportStatus status;
  final int count;
  final String? message;
  final String? location;
  final String? filePath;

  bool get busy =>
      status == ExportStatus.authenticating ||
      status == ExportStatus.generating;

  ExportState copyWith({
    ExportStatus? status,
    int? count,
    String? message,
    String? location,
    String? filePath,
  }) =>
      ExportState(
        status: status ?? this.status,
        count: count ?? this.count,
        message: message,
        location: location ?? this.location,
        filePath: filePath ?? this.filePath,
      );

  @override
  List<Object?> get props => [status, count, message, location, filePath];
}

class ExportBloc extends Bloc<ExportEvent, ExportState> {
  ExportBloc({
    required FeedbackRepository repository,
    required AuthRepository auth,
    required BiometricService biometrics,
    required CsvService csv,
    required ExportStorageService storage,
    DateTime Function() now = DateTime.now,
  })  : _repository = repository,
        _auth = auth,
        _biometrics = biometrics,
        _csv = csv,
        _storage = storage,
        _now = now,
        super(const ExportState()) {
    on<ExportStarted>(_onStarted);
    on<ExportRequested>(_onRequested);
    on<ExportShareRequested>(_onShare);
  }

  final FeedbackRepository _repository;
  final AuthRepository _auth;
  final BiometricService _biometrics;
  final CsvService _csv;
  final ExportStorageService _storage;
  final DateTime Function() _now;

  Future<void> _onStarted(ExportStarted e, Emitter<ExportState> emit) async {
    final all = await _repository.getAll();
    emit(state.copyWith(count: all.length));
  }

  Future<void> _onRequested(
      ExportRequested e, Emitter<ExportState> emit) async {
    if (state.busy) return;

    emit(state.copyWith(status: ExportStatus.authenticating));
    final result = await _biometrics.authenticate(
        reason: "Confirm it's you to export feedback data");

    if (result != AuthResult.success) {
      emit(state.copyWith(
        status: ExportStatus.failure,
        message: switch (result) {
          AuthResult.cancelled =>
            'Authentication was cancelled. Export blocked.',
          AuthResult.unavailable =>
            'Set up a screen lock or biometrics on this device to export.',
          _ => 'Authentication failed. Export blocked.',
        },
      ));
      return;
    }

    emit(state.copyWith(status: ExportStatus.generating));
    try {
      final items = await _repository.getAll();
      if (items.isEmpty) {
        emit(state.copyWith(
            status: ExportStatus.failure,
            count: 0,
            message: 'There is no feedback to export yet.'));
        return;
      }
      final owner = await _auth.restoreSession() ?? 'unknown';
      final csv = _csv.build(items, deviceOwner: owner);
      final t = _now();
      String two(int n) => n.toString().padLeft(2, '0');
      final name =
          'feedbackhub_${t.year}${two(t.month)}${two(t.day)}_${two(t.hour)}${two(t.minute)}${two(t.second)}.csv';
      final saved = await _storage.saveCsv(name, csv);
      emit(state.copyWith(
        status: ExportStatus.success,
        count: items.length,
        location: saved.displayLocation,
        filePath: saved.filePath,
      ));
    } on ExportStorageException catch (ex) {
      emit(state.copyWith(status: ExportStatus.failure, message: ex.message));
    } catch (_) {
      emit(state.copyWith(
          status: ExportStatus.failure,
          message: 'Export failed unexpectedly. Please try again.'));
    }
  }

  Future<void> _onShare(
      ExportShareRequested e, Emitter<ExportState> emit) async {
    final path = state.filePath;
    if (path == null) return;
    try {
      await _storage.share(path);
    } catch (_) {
      emit(state.copyWith(
          status: ExportStatus.failure,
          message: 'Could not open the share sheet.'));
    }
  }
}
