// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'historique_activite_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class HistoriqueActiviteAdapter extends TypeAdapter<HistoriqueActivite> {
  @override
  final int typeId = 2;

  @override
  HistoriqueActivite read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return HistoriqueActivite(
      id: fields[0] as int,
      agentId: fields[1] as int,
      dateActivite: fields[2] as DateTime,
      activite: fields[3] as String,
      magasinId: fields[4] as int?,
      latitude: fields[5] as double?,
      longitude: fields[6] as double?,
      agentPrenom: fields[7] as String,
    );
  }

  @override
  void write(BinaryWriter writer, HistoriqueActivite obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.agentId)
      ..writeByte(2)
      ..write(obj.dateActivite)
      ..writeByte(3)
      ..write(obj.activite)
      ..writeByte(4)
      ..write(obj.magasinId)
      ..writeByte(5)
      ..write(obj.latitude)
      ..writeByte(6)
      ..write(obj.longitude)
      ..writeByte(7)
      ..write(obj.agentPrenom);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HistoriqueActiviteAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
