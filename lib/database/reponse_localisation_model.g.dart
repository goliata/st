// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reponse_localisation_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ReponseLocalisationAdapter extends TypeAdapter<ReponseLocalisation> {
  @override
  final int typeId = 13;

  @override
  ReponseLocalisation read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ReponseLocalisation(
      id: fields[0] as int,
      sondage: fields[1] as int,
      latitude: fields[2] as double,
      longitude: fields[3] as double,
      localisation: fields[4] as String?,
      agentId: fields[5] as int,
      agentPrenom: fields[6] as String,
    );
  }

  @override
  void write(BinaryWriter writer, ReponseLocalisation obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.sondage)
      ..writeByte(2)
      ..write(obj.latitude)
      ..writeByte(3)
      ..write(obj.longitude)
      ..writeByte(4)
      ..write(obj.localisation)
      ..writeByte(5)
      ..write(obj.agentId)
      ..writeByte(6)
      ..write(obj.agentPrenom);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReponseLocalisationAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
