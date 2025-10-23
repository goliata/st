import 'package:hive/hive.dart';

part 'visites_model.g.dart'; // Nécessaire pour générer les adaptateurs Hive

@HiveType(typeId: 8) // Assurez-vous que chaque modèle a un typeId unique
class Visites {
  @HiveField(0)
  final int id; // Identifiant unique
  @HiveField(1)
  final int magasinCode; // Référence au magasin
  @HiveField(2)
  final DateTime dateVisite; // Date de la visite
  @HiveField(3)
  final String? commentaires; // Commentaires sur la visite
  @HiveField(4)
  final int? agent; // Référence à l'agent (peut être nul)

  Visites({
    required this.id,
    required this.magasinCode,
    required this.dateVisite,
    this.commentaires,
    this.agent,
  });

  // Factory pour convertir les données de l'API en objet Visites
  factory Visites.fromJson(Map<String, dynamic> json) {
    return Visites(
      id: json['id'] as int,
      magasinCode: json['magasin_code'] as int,
      dateVisite: DateTime.parse(json['date_visite']),
      commentaires: json['commentaires'] as String?,
      agent: json['agent'] as int?,
    );
  }

  // Méthode pour convertir un objet Visites en JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'magasin_code': magasinCode,
      'date_visite': dateVisite.toIso8601String(),
      'commentaires': commentaires,
      'agent': agent,
    };
  }

  // Méthode pour sauvegarder une visite dans Hive
  Future<void> saveVisite(Box<Visites> box) async {
    await box.put(id, this);

  }

  // Méthode statique pour récupérer toutes les visites
  static List<Visites> getAll(Box<Visites> box) {
    return box.values.toList();
  }

  // Méthode statique pour récupérer les visites par période
  static List<Visites> getVisitesParPeriode(Box<Visites> box, int agentId, {DateTime? debut, DateTime? fin}) {
    return box.values.where((visite) {
      final appartientAgent = visite.agent == agentId;
      final dansPeriode = (debut == null || visite.dateVisite.isAfter(debut.subtract(const Duration(days: 1)))) &&
                          (fin == null || visite.dateVisite.isBefore(fin.add(const Duration(days: 1))));
      return appartientAgent && dansPeriode;
    }).toList();
  }
}
