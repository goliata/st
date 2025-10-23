// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'commandes_produits_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CommandesProduitsAdapter extends TypeAdapter<CommandesProduits> {
  @override
  final int typeId = 1;

  @override
  CommandesProduits read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CommandesProduits(
      id: fields[0] as int,
      commandeId: fields[1] as int,
      produitCode: fields[2] as int,
      nom: fields[3] as String,
      quantite: fields[4] as int,
      poidTotal: fields[5] as double,
      prixTotal: fields[6] as double,
    );
  }

  @override
  void write(BinaryWriter writer, CommandesProduits obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.commandeId)
      ..writeByte(2)
      ..write(obj.produitCode)
      ..writeByte(3)
      ..write(obj.nom)
      ..writeByte(4)
      ..write(obj.quantite)
      ..writeByte(5)
      ..write(obj.poidTotal)
      ..writeByte(6)
      ..write(obj.prixTotal);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CommandesProduitsAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
