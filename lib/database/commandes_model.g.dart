// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'commandes_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CommandeAdapter extends TypeAdapter<Commande> {
  @override
  final int typeId = 0;

  @override
  Commande read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Commande(
      id: fields[0] as int,
      magasinCode: fields[1] as int,
      dateCommande: fields[2] as String,
      agent: fields[3] as int,
      montant: fields[4] as double,
      estPaye: fields[5] as bool,
      traiter: fields[6] as bool,
      commentaire: fields[7] as String,
      magasinNom: fields[8] as String,
      agentPrenom: fields[9] as String,
      poidTotal: fields[10] as double,
    );
  }

  @override
  void write(BinaryWriter writer, Commande obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.magasinCode)
      ..writeByte(2)
      ..write(obj.dateCommande)
      ..writeByte(3)
      ..write(obj.agent)
      ..writeByte(4)
      ..write(obj.montant)
      ..writeByte(5)
      ..write(obj.estPaye)
      ..writeByte(6)
      ..write(obj.traiter)
      ..writeByte(7)
      ..write(obj.commentaire)
      ..writeByte(8)
      ..write(obj.magasinNom)
      ..writeByte(9)
      ..write(obj.agentPrenom)
      ..writeByte(10)
      ..write(obj.poidTotal);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CommandeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
