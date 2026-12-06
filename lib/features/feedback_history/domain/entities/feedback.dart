import 'package:equatable/equatable.dart';

import 'user_details.dart';

class Feedback extends Equatable {
  const Feedback({
    required this.id,
    required this.userDetails,
    required this.bugDescription,
    required this.deviceInformation,
    required this.mediaPaths,
    required this.createdAt,
  });

  /// UUID v4. Doubles as the reference ID shown to the user.
  final String id;
  final UserDetails userDetails;
  final String bugDescription;
  final String deviceInformation;
  final List<String> mediaPaths;
  final DateTime createdAt;

  Feedback copyWith({
    UserDetails? userDetails,
    String? bugDescription,
    String? deviceInformation,
    List<String>? mediaPaths,
  }) =>
      Feedback(
        id: id,
        userDetails: userDetails ?? this.userDetails,
        bugDescription: bugDescription ?? this.bugDescription,
        deviceInformation: deviceInformation ?? this.deviceInformation,
        mediaPaths: mediaPaths ?? this.mediaPaths,
        createdAt: createdAt,
      );

  @override
  List<Object?> get props => [
        id,
        userDetails,
        bugDescription,
        deviceInformation,
        mediaPaths,
        createdAt,
      ];
}
