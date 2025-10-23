// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sondages_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SondagesAdapter extends TypeAdapter<Sondages> {
  @override
  final int typeId = 10;

  @override
  Sondages read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Sondages(
      id: fields[0] as int,
      dateCreation: fields[1] as DateTime,
      contenuTexte: fields[2] as String,
      typeReponse: fields[3] as String,
    );
  }

  @override
  void write(BinaryWriter writer, Sondages obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.dateCreation)
      ..writeByte(2)
      ..write(obj.contenuTexte)
      ..writeByte(3)
      ..write(obj.typeReponse);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SondagesAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
