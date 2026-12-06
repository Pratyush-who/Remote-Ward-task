import 'package:remoteward/features/feedback_history/domain/entities/feedback.dart';
import 'package:remoteward/features/feedback_history/domain/entities/user_details.dart';

Feedback sampleFeedback({
  String id = 'id-1',
  String desc = 'App crashes on launch',
  List<String> media = const [],
  DateTime? at,
}) {
  final t = at ?? DateTime(2026, 1, 2, 3, 4);
  return Feedback(
    id: id,
    userDetails: UserDetails(
      id: 'u-$id',
      name: 'Jane Cooper',
      email: 'jane@example.com',
      phone: '+1 555 0100',
      createdAt: t,
    ),
    bugDescription: desc,
    deviceInformation: 'Google Pixel · Android 14 · App v1.0.0',
    mediaPaths: media,
    createdAt: t,
  );
}
