// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'produits_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ProduitsAdapter extends TypeAdapter<Produits> {
  @override
  final int typeId = 5;

  @override
  Produits read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Produits(
      id: fields[0] as int,
      nom: fields[1] as String,
      code: fields[2] as int,
      tarif1: fields[3] as double,
      tarif2: fields[4] as double,
      tarif3: fields[5] as double,
      tarif4: fields[6] as double,
      poid: fields[7] as double,
    );
  }

  @override
  void write(BinaryWriter writer, Produits obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.nom)
      ..writeByte(2)
      ..write(obj.code)
      ..writeByte(3)
      ..write(obj.tarif1)
      ..writeByte(4)
      ..write(obj.tarif2)
      ..writeByte(5)
      ..write(obj.tarif3)
      ..writeByte(6)
      ..write(obj.tarif4)
      ..writeByte(7)
      ..write(obj.poid);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProduitsAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
