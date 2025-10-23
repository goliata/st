// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'prospection_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ProspectionAdapter extends TypeAdapter<Prospection> {
  @override
  final int typeId = 6;

  @override
  Prospection read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Prospection(
      id: fields[0] as int,
      magasinCode: fields[1] as int,
      date: fields[2] as DateTime,
      prochaineVisite: fields[3] as DateTime?,
      rdv: fields[4] as DateTime?,
      commentaires: fields[5] as String?,
      agentId: fields[6] as int,
    );
  }

  @override
  void write(BinaryWriter writer, Prospection obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.magasinCode)
      ..writeByte(2)
      ..write(obj.date)
      ..writeByte(3)
      ..write(obj.prochaineVisite)
      ..writeByte(4)
      ..write(obj.rdv)
      ..writeByte(5)
      ..write(obj.commentaires)
      ..writeByte(6)
      ..write(obj.agentId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProspectionAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
