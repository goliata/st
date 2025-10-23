import 'package:hive/hive.dart';

part 'sondages_model.g.dart'; // Nécessaire pour générer l'adaptateur Hive

@HiveType(typeId: 10) // Assurez-vous que chaque modèle a un typeId unique
class Sondages {
  @HiveField(0)
  final int id; // Identifiant unique du sondage
  @HiveField(1)
  final DateTime dateCreation; // Date de création du sondage
  @HiveField(2)
  final String contenuTexte; // Contenu du sondage (question)
  @HiveField(3)
  final String typeReponse; // Type de réponse attendue (photo, localisation, texte)

  Sondages({
    required this.id,
    required this.dateCreation,
    required this.contenuTexte,
    required this.typeReponse,
  });

  // Factory pour convertir les données d'une source (par exemple, API) en objet Sondages
  factory Sondages.fromJson(Map<String, dynamic> json) {
    return Sondages(
      id: json['id'] as int,
      dateCreation: DateTime.parse(json['date_creation']),
      contenuTexte: json['contenu_texte'] as String,
      typeReponse: json['type_reponse'] as String,
    );
  }

  // Méthode pour convertir un objet Sondages en JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date_creation': dateCreation.toIso8601String(),
      'contenu_texte': contenuTexte,
      'type_reponse': typeReponse,
    };
  }

  // Méthode pour sauvegarder un sondage dans Hive
  Future<void> saveSondage(Box<Sondages> box) async {
    await box.put(id, this);
  }

  // Méthode statique pour récupérer tous les sondages
  static List<Sondages> getAll(Box<Sondages> box) {
    return box.values.toList();
  }

  // Méthode statique pour récupérer un sondage par ID
  static Sondages? getSondageParId(Box<Sondages> box, int sondageId) {
    return box.get(sondageId);
  }
}
