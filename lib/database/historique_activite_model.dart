import 'package:hive/hive.dart';

part 'historique_activite_model.g.dart'; // Génération des adaptateurs Hive

@HiveType(typeId: 2) // Assurez-vous que l'ID est unique dans votre application
class HistoriqueActivite {
  @HiveField(0)
  final int id; // ID unique de l'activité
  @HiveField(1)
  final int agentId; // ID de l'agent
  @HiveField(2)
  final DateTime dateActivite; // Date et heure de l'activité
  @HiveField(3)
  final String activite; // Description de l'activité
  @HiveField(4)
  final int? magasinId; // ID du magasin (peut être nul)
  @HiveField(5)
  final double? latitude; // Latitude de l'activité (peut être nul)
  @HiveField(6)
  final double? longitude; // Longitude de l'activité (peut être nul)
  @HiveField(7)
  final String agentPrenom;

  HistoriqueActivite({
    required this.id,
    required this.agentId,
    required this.dateActivite,
    required this.activite,
    this.magasinId,
    this.latitude,
    this.longitude,
    required this.agentPrenom,
  });

  // Méthode pour sauvegarder dans Hive
  Future<void> saveActivite(Box<HistoriqueActivite> box) async {
    await box.put(id, this);
  }

  // Méthode statique pour récupérer les activités par agent
  static List<HistoriqueActivite> findByAgentId(
      Box<HistoriqueActivite> box, int agentId) {
    return box.values.where((entry) => entry.agentId == agentId).toList();
  }
}
