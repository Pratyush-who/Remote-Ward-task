import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

/// In-memory draft of the submission currently being filled in. Nothing here
/// touches Hive; the final entry is only written on Submit.
class FeedbackDraft extends Equatable {
  const FeedbackDraft({
    required this.submissionId,
    this.name = '',
    this.email = '',
    this.phone = '',
    this.bugDescription = '',
    this.mediaPaths = const [],
  });

  /// Generated once per flow; becomes the Feedback UUID so a retried/double
  /// submit can never create a duplicate record.
  final String submissionId;
  final String name;
  final String email;
  final String phone;
  final String bugDescription;
  final List<String> mediaPaths;

  FeedbackDraft copyWith({
    String? name,
    String? email,
    String? phone,
    String? bugDescription,
    List<String>? mediaPaths,
  }) =>
      FeedbackDraft(
        submissionId: submissionId,
        name: name ?? this.name,
        email: email ?? this.email,
        phone: phone ?? this.phone,
        bugDescription: bugDescription ?? this.bugDescription,
        mediaPaths: mediaPaths ?? this.mediaPaths,
      );

  @override
  List<Object?> get props =>
      [submissionId, name, email, phone, bugDescription, mediaPaths];
}

class FeedbackFlowCubit extends Cubit<FeedbackDraft> {
  FeedbackFlowCubit({Uuid uuid = const Uuid()})
      : _uuid = uuid,
        super(FeedbackDraft(submissionId: uuid.v4()));

  final Uuid _uuid;

  void saveUserDetails({
    required String name,
    required String email,
    required String phone,
  }) =>
      emit(state.copyWith(name: name, email: email, phone: phone));

  void saveBugDescription(String text) =>
      emit(state.copyWith(bugDescription: text));

  void saveMediaPaths(List<String> paths) =>
      emit(state.copyWith(mediaPaths: List.unmodifiable(paths)));

  /// Starts a brand-new submission (new UUID). Persisted data is untouched.
  void reset() => emit(FeedbackDraft(submissionId: _uuid.v4()));
}
