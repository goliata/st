// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'visites_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class VisitesAdapter extends TypeAdapter<Visites> {
  @override
  final int typeId = 8;

  @override
  Visites read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Visites(
      id: fields[0] as int,
      magasinCode: fields[1] as int,
      dateVisite: fields[2] as DateTime,
      commentaires: fields[3] as String?,
      agent: fields[4] as int?,
    );
  }

  @override
  void write(BinaryWriter writer, Visites obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.magasinCode)
      ..writeByte(2)
      ..write(obj.dateVisite)
      ..writeByte(3)
      ..write(obj.commentaires)
      ..writeByte(4)
      ..write(obj.agent);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VisitesAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
