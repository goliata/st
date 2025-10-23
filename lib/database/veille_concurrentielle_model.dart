import 'package:hive/hive.dart';

part 'veille_concurrentielle_model.g.dart'; // Nécessaire pour générer les adaptateurs Hive

@HiveType(typeId: 7) // Assurez-vous que chaque modèle a un typeId unique
class VeilleConcurrentielle {
  @HiveField(0)
  final int id; // Identifiant unique
  @HiveField(1)
  final int magasinCode; // Référence au magasin
  @HiveField(2)
  final DateTime date; // Date de l'observation
  @HiveField(3)
  final String? photo; // Chemin ou URL de la photo
  @HiveField(4)
  final String? commentaires; // Commentaires sur l'observation
  @HiveField(5)
  final int agent;
  @HiveField(6)
  final String agentPrenom;
  @HiveField(7)
  final String magasinNom;

  VeilleConcurrentielle({
    required this.id,
    required this.magasinCode,
    required this.date,
    this.photo,
    this.commentaires,
    required this.agent,
    required this.agentPrenom,
    required this.magasinNom,
  });

  // Factory pour convertir les données de l'API en objet VeilleConcurrentielle
  factory VeilleConcurrentielle.fromJson(Map<String, dynamic> json) {
    return VeilleConcurrentielle(
      id: json['id'] as int,
      magasinCode: json['magasin_code'] as int,
      date: DateTime.parse(json['date']),
      photo: json['photo'] as String?,
      commentaires: json['commentaires'] as String?,
      agent: json['agent'] as int,
      agentPrenom: json['agent_prenom'] as String,
      magasinNom: json['magasin_nom'] as String,
    );
  }

  // Méthode pour convertir un objet VeilleConcurrentielle en JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'magasin_code': magasinCode,
      'date': date.toIso8601String(),
      'photo': photo,
      'commentaires': commentaires,
      'agent': agent,
    };
  }

  // Méthode pour sauvegarder une veille concurrentielle dans Hive
  Future<void> saveVeilleConcurrentielle(Box<VeilleConcurrentielle> box) async {
    await box.put(id, this);

  }

  // Méthode statique pour récupérer toutes les veilles concurrentielles
  static List<VeilleConcurrentielle> getAll(Box<VeilleConcurrentielle> box) {
    return box.values.toList();
  }
}
