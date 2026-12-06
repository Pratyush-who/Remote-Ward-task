import 'package:hive/hive.dart';

import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/user_details.dart';

/// Hand-written adapter (no code generation). Fields are index-keyed so new
/// fields can be appended without breaking previously stored data.
class UserDetailsAdapter extends TypeAdapter<UserDetails> {
  @override
  final int typeId = HiveTypeIds.userDetails;

  @override
  UserDetails read(BinaryReader reader) {
    final n = reader.readByte();
    final f = <int, dynamic>{
      for (var i = 0; i < n; i++) reader.readByte(): reader.read(),
    };
    return UserDetails(
      id: f[0] as String,
      name: f[1] as String,
      email: f[2] as String,
      phone: f[3] as String,
      createdAt: DateTime.fromMillisecondsSinceEpoch(f[4] as int),
    );
  }

  @override
  void write(BinaryWriter writer, UserDetails obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.email)
      ..writeByte(3)
      ..write(obj.phone)
      ..writeByte(4)
      ..write(obj.createdAt.millisecondsSinceEpoch);
  }
}
