// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'paiements_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PaiementAdapter extends TypeAdapter<Paiement> {
  @override
  final int typeId = 4;

  @override
  Paiement read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Paiement(
      idPaiement: fields[0] as int,
      commandeId: fields[1] as int,
      montant: fields[2] as int,
      datePaiement: fields[3] as DateTime,
      commentaire: fields[4] as String?,
      agentId: fields[5] as int?,
    );
  }

  @override
  void write(BinaryWriter writer, Paiement obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.idPaiement)
      ..writeByte(1)
      ..write(obj.commandeId)
      ..writeByte(2)
      ..write(obj.montant)
      ..writeByte(3)
      ..write(obj.datePaiement)
      ..writeByte(4)
      ..write(obj.commentaire)
      ..writeByte(5)
      ..write(obj.agentId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PaiementAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
