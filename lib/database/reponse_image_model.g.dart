// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reponse_image_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ReponseImageAdapter extends TypeAdapter<ReponseImage> {
  @override
  final int typeId = 12;

  @override
  ReponseImage read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ReponseImage(
      id: fields[0] as int,
      sondage: fields[1] as int,
      image: fields[2] as String,
      agentId: fields[3] as int,
      agentPrenom: fields[4] as String,
    );
  }

  @override
  void write(BinaryWriter writer, ReponseImage obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.sondage)
      ..writeByte(2)
      ..write(obj.image)
      ..writeByte(3)
      ..write(obj.agentId)
      ..writeByte(4)
      ..write(obj.agentPrenom);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReponseImageAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
