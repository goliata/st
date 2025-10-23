// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'magasins_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class MagasinAdapter extends TypeAdapter<Magasin> {
  @override
  final int typeId = 3;

  @override
  Magasin read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Magasin(
      id: fields[0] as int,
      photo: fields[1] as String?,
      nom: fields[2] as String,
      proprietaire: fields[3] as String,
      contact: fields[4] as int?,
      code: fields[5] as int,
      agent: fields[6] as int,
      localisation: fields[7] as String?,
      latitude: fields[8] as double,
      longitude: fields[9] as double,
      agentPrenom: fields[10] as String,
    );
  }

  @override
  void write(BinaryWriter writer, Magasin obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.photo)
      ..writeByte(2)
      ..write(obj.nom)
      ..writeByte(3)
      ..write(obj.proprietaire)
      ..writeByte(4)
      ..write(obj.contact)
      ..writeByte(5)
      ..write(obj.code)
      ..writeByte(6)
      ..write(obj.agent)
      ..writeByte(7)
      ..write(obj.localisation)
      ..writeByte(8)
      ..write(obj.latitude)
      ..writeByte(9)
      ..write(obj.longitude)
      ..writeByte(10)
      ..write(obj.agentPrenom);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MagasinAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
