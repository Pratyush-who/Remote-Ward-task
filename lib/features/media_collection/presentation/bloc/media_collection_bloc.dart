import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../../../services/database/database_exception.dart';
import '../../../../services/device/device_info_service.dart';
import '../../../../services/storage/media_storage_service.dart';
import '../../../feedback_flow/feedback_flow_cubit.dart';
import '../../../feedback_history/domain/entities/feedback.dart';
import '../../../feedback_history/domain/entities/user_details.dart';
import '../../../feedback_history/domain/repositories/feedback_repository.dart';

sealed class MediaCollectionEvent extends Equatable {
  const MediaCollectionEvent();
  @override
  List<Object?> get props => [];
}

class MediaRestored extends MediaCollectionEvent {
  const MediaRestored();
}

class MediaImagesRequested extends MediaCollectionEvent {
  const MediaImagesRequested();
}

class MediaVideoRequested extends MediaCollectionEvent {
  const MediaVideoRequested();
}

class MediaRemoved extends MediaCollectionEvent {
  const MediaRemoved(this.path);
  final String path;
  @override
  List<Object?> get props => [path];
}

class MediaSubmitted extends MediaCollectionEvent {
  const MediaSubmitted();
}

class MediaErrorDismissed extends MediaCollectionEvent {
  const MediaErrorDismissed();
}

enum MediaStatus { idle, picking, submitting, success, failure }

class MediaCollectionState extends Equatable {
  const MediaCollectionState({
    this.items = const [],
    this.status = MediaStatus.idle,
    this.error,
    this.submittedId,
  });

  final List<MediaItem> items;
  final MediaStatus status;
  final String? error;
  final String? submittedId;

  bool get busy =>
      status == MediaStatus.picking || status == MediaStatus.submitting;

  MediaCollectionState copyWith({
    List<MediaItem>? items,
    MediaStatus? status,
    String? error,
    bool clearError = false,
    String? submittedId,
  }) =>
      MediaCollectionState(
        items: items ?? this.items,
        status: status ?? this.status,
        error: clearError ? null : (error ?? this.error),
        submittedId: submittedId ?? this.submittedId,
      );

  @override
  List<Object?> get props => [items, status, error, submittedId];
}

class MediaCollectionBloc
    extends Bloc<MediaCollectionEvent, MediaCollectionState> {
  MediaCollectionBloc({
    required FeedbackFlowCubit flow,
    required MediaStorageService media,
    required FeedbackRepository repository,
    required DeviceInfoService deviceInfo,
    Uuid uuid = const Uuid(),
  })  : _flow = flow,
        _media = media,
        _repository = repository,
        _deviceInfo = deviceInfo,
        _uuid = uuid,
        super(const MediaCollectionState()) {
    on<MediaRestored>(_onRestored);
    on<MediaImagesRequested>(_onImages);
    on<MediaVideoRequested>(_onVideo);
    on<MediaRemoved>(_onRemoved);
    on<MediaSubmitted>(_onSubmitted);
    on<MediaErrorDismissed>(
        (e, emit) => emit(state.copyWith(status: MediaStatus.idle, clearError: true)));
  }

  final FeedbackFlowCubit _flow;
  final MediaStorageService _media;
  final FeedbackRepository _repository;
  final DeviceInfoService _deviceInfo;
  final Uuid _uuid;

  Future<void> _onRestored(
      MediaRestored e, Emitter<MediaCollectionState> emit) async {
    final restored = <MediaItem>[];
    for (final path in _flow.state.mediaPaths) {
      final item = await _media.describe(path);
      if (item != null) restored.add(item);
    }
    emit(state.copyWith(items: restored));
  }

  Future<void> _onImages(
      MediaImagesRequested e, Emitter<MediaCollectionState> emit) async {
    if (state.busy) return;
    emit(state.copyWith(status: MediaStatus.picking, clearError: true));
    try {
      final picked = await _media.pickImages();
      _setItems([...state.items, ...picked], emit);
    } on MediaStorageException catch (ex) {
      emit(state.copyWith(status: MediaStatus.failure, error: ex.message));
    }
  }

  Future<void> _onVideo(
      MediaVideoRequested e, Emitter<MediaCollectionState> emit) async {
    if (state.busy) return;
    emit(state.copyWith(status: MediaStatus.picking, clearError: true));
    try {
      final v = await _media.pickVideo();
      _setItems([...state.items, ?v], emit);
    } on MediaStorageException catch (ex) {
      emit(state.copyWith(status: MediaStatus.failure, error: ex.message));
    }
  }

  void _setItems(List<MediaItem> items, Emitter<MediaCollectionState> emit) {
    _flow.saveMediaPaths(items.map((i) => i.path).toList());
    emit(state.copyWith(
        items: items, status: MediaStatus.idle, clearError: true));
  }

  Future<void> _onRemoved(
      MediaRemoved e, Emitter<MediaCollectionState> emit) async {
    final remaining = state.items.where((i) => i.path != e.path).toList();
    _setItems(remaining, emit);
    await _media.delete(e.path);
  }

  Future<void> _onSubmitted(
      MediaSubmitted e, Emitter<MediaCollectionState> emit) async {
    // Guards double-taps and re-submission after success.
    if (state.status == MediaStatus.submitting ||
        state.status == MediaStatus.success) {
      return;
    }
    emit(state.copyWith(status: MediaStatus.submitting, clearError: true));
    try {
      final draft = _flow.state;
      final device = await _deviceInfo.collect();
      final now = DateTime.now();
      final feedback = Feedback(
        id: draft.submissionId,
        userDetails: UserDetails(
          id: _uuid.v4(),
          name: draft.name,
          email: draft.email,
          phone: draft.phone,
          createdAt: now,
        ),
        bugDescription: draft.bugDescription,
        deviceInformation: device.summary,
        mediaPaths: state.items.map((i) => i.path).toList(),
        createdAt: now,
      );
      await _repository.add(feedback);
      emit(state.copyWith(
          status: MediaStatus.success, submittedId: feedback.id));
    } on DatabaseException catch (ex) {
      emit(state.copyWith(status: MediaStatus.failure, error: ex.message));
    } catch (_) {
      emit(state.copyWith(
          status: MediaStatus.failure,
          error: 'Something went wrong while saving. Please try again.'));
    }
  }
}
