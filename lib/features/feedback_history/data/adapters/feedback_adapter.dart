import 'package:hive/hive.dart';

import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/feedback.dart';
import '../../domain/entities/user_details.dart';

class FeedbackAdapter extends TypeAdapter<Feedback> {
  @override
  final int typeId = HiveTypeIds.feedback;

  @override
  Feedback read(BinaryReader reader) {
    final n = reader.readByte();
    final f = <int, dynamic>{
      for (var i = 0; i < n; i++) reader.readByte(): reader.read(),
    };
    return Feedback(
      id: f[0] as String,
      userDetails: f[1] as UserDetails,
      bugDescription: f[2] as String,
      deviceInformation: f[3] as String,
      mediaPaths: (f[4] as List).cast<String>(),
      createdAt: DateTime.fromMillisecondsSinceEpoch(f[5] as int),
    );
  }

  @override
  void write(BinaryWriter writer, Feedback obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.userDetails)
      ..writeByte(2)
      ..write(obj.bugDescription)
      ..writeByte(3)
      ..write(obj.deviceInformation)
      ..writeByte(4)
      ..write(obj.mediaPaths)
      ..writeByte(5)
      ..write(obj.createdAt.millisecondsSinceEpoch);
  }
}
