import 'package:hive/hive.dart';

part 'prospection_model.g.dart'; // Nécessaire pour générer les adaptateurs Hive

@HiveType(typeId: 6) // Assurez-vous que chaque modèle a un typeId unique
class Prospection {
  @HiveField(0)
  final int id; // Identifiant unique
  @HiveField(1)
  final int magasinCode; // Référence au magasin
  @HiveField(2)
  final DateTime date; // Date de la prospection
  @HiveField(3)
  final DateTime? prochaineVisite; // Date de la prochaine visite
  @HiveField(4)
  final DateTime? rdv; // Rendez-vous planifié
  @HiveField(5)
  final String? commentaires; // Commentaires sur la prospection
  @HiveField(6)
  final int agentId; // Référence à l'agent

  Prospection({
    required this.id,
    required this.magasinCode,
    required this.date,
    this.prochaineVisite,
    this.rdv,
    this.commentaires,
    required this.agentId,
  });

  // Factory pour convertir les données de l'API en objet Prospection
  factory Prospection.fromJson(Map<String, dynamic> json) {
    return Prospection(
      id: json['id'] as int,
      magasinCode: json['magasin_code'] as int,
      date: DateTime.parse(json['date']),
      prochaineVisite: json['prochaine_visite'] != null
          ? DateTime.parse(json['prochaine_visite'])
          : null,
      rdv: json['rdv'] != null ? DateTime.parse(json['rdv']) : null,
      commentaires: json['commentaires'] as String?,
      agentId: json['agent_id'] as int,
    );
  }

  // Méthode pour convertir un objet Prospection en JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'magasin_code': magasinCode,
      'date': date.toIso8601String(),
      'prochaine_visite': prochaineVisite?.toIso8601String(),
      'rdv': rdv?.toIso8601String(),
      'commentaires': commentaires,
      'agent_id': agentId,
    };
  }

  // Méthode pour sauvegarder une prospection dans Hive
  Future<void> saveProspection(Box<Prospection> box) async {
    await box.put(id, this);

  }

  // Méthode statique pour récupérer toutes les prospections
  static List<Prospection> getAll(Box<Prospection> box) {
    return box.values.toList();
  }
}
