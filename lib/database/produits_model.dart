import 'package:hive/hive.dart';

part 'produits_model.g.dart'; // Nécessaire pour générer les adaptateurs Hive

@HiveType(typeId: 5) // Assurez-vous que chaque modèle a un typeId unique
class Produits {
  @HiveField(0)
  final int id; // Identifiant unique du produit
  @HiveField(1)
  final String nom; // Nom du produit
  @HiveField(2)
  final int code; // Code unique du produit
  @HiveField(3)
  final double tarif1; // Prix du produit
  @HiveField(4)
  final double tarif2; // Prix du produit
  @HiveField(5)
  final double tarif3; // Prix du produit
  @HiveField(6)
  final double tarif4; // Prix du produit
  @HiveField(7)
  final double poid; // Prix du produit

  Produits({
    required this.id,
    required this.nom,
    required this.code,
    required this.tarif1,
    required this.tarif2,
    required this.tarif3,
    required this.tarif4,
    required this.poid,
  });

  // Factory pour convertir les données de l'API en objet Produit
  factory Produits.fromJson(Map<String, dynamic> json) {
    return Produits(
      id: json['id'] as int,
      nom: json['nom'] as String,
      code: json['code'] as int,
      tarif1: json['prix'] as double,
      tarif2: json['prix'] as double,
      tarif3: json['prix'] as double,
      tarif4: json['prix'] as double,
      poid: json['prix'] as double,
    );
  }

  // Méthode pour convertir un objet Produit en JSON
  // Modifie la méthode toJson pour convertir tous les types en String
  Map<String, String> toJson() {
    return {
      'id': id.toString(),
      'nom': nom,
      'code': code.toString(),
      'tarif1': tarif1.toString(),
      'tarif2': tarif2.toString(),
      'tarif3': tarif3.toString(),
      'tarif4': tarif4.toString(),
      'poid': poid.toString(),
    };
  }

  // Méthode pour sauvegarder un produit dans Hive
  Future<void> saveProduit(Box<Produits> box) async {
    await box.put(id, this);
  }

  // Méthode statique pour récupérer tous les produits
  static List<Produits> getAll(Box<Produits> box) {
    return box.values.toList();
  }
}
