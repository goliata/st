// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'agents_commerciaux_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AgentsCommerciauxAdapter extends TypeAdapter<AgentsCommerciaux> {
  @override
  final int typeId = 9;

  @override
  AgentsCommerciaux read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AgentsCommerciaux(
      id: fields[0] as int,
      nom: fields[1] as String,
      prenom: fields[2] as String,
      contact: fields[3] as String?,
      motDePasse: fields[4] as String,
    );
  }

  @override
  void write(BinaryWriter writer, AgentsCommerciaux obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.nom)
      ..writeByte(2)
      ..write(obj.prenom)
      ..writeByte(3)
      ..write(obj.contact)
      ..writeByte(4)
      ..write(obj.motDePasse);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AgentsCommerciauxAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
