// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'veille_concurrentielle_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class VeilleConcurrentielleAdapter extends TypeAdapter<VeilleConcurrentielle> {
  @override
  final int typeId = 7;

  @override
  VeilleConcurrentielle read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return VeilleConcurrentielle(
      id: fields[0] as int,
      magasinCode: fields[1] as int,
      date: fields[2] as DateTime,
      photo: fields[3] as String?,
      commentaires: fields[4] as String?,
      agent: fields[5] as int,
      agentPrenom: fields[6] as String,
      magasinNom: fields[7] as String,
    );
  }

  @override
  void write(BinaryWriter writer, VeilleConcurrentielle obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.magasinCode)
      ..writeByte(2)
      ..write(obj.date)
      ..writeByte(3)
      ..write(obj.photo)
      ..writeByte(4)
      ..write(obj.commentaires)
      ..writeByte(5)
      ..write(obj.agent)
      ..writeByte(6)
      ..write(obj.agentPrenom)
      ..writeByte(7)
      ..write(obj.magasinNom);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VeilleConcurrentielleAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
