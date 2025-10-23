import 'package:hive/hive.dart';

part 'magasins_model.g.dart'; // Nécessaire pour générer les adaptateurs Hive

@HiveType(typeId: 3) // Assurez-vous que chaque modèle a un typeId unique
class Magasin {
  @HiveField(0)
  final int id; // Identifiant unique
  @HiveField(1)
  final String? photo; // URL ou chemin de la photo
  @HiveField(2)
  final String nom; // Nom du magasin
  @HiveField(3)
  final String proprietaire; // Propriétaire du magasin
  @HiveField(4)
  final int? contact; // Contact téléphonique
  @HiveField(5)
  final int code; // Code unique du magasin
  @HiveField(6)
  final int agent; // Référence à un agent
  @HiveField(7)
  final String? localisation; // Description textuelle de la localisation
  @HiveField(8)
  final double latitude; // Latitude géographique
  @HiveField(9)
  final double longitude; // Longitude géographique
  @HiveField(10)
  final String agentPrenom; // Longitude géographique

  Magasin({
    required this.id,
    this.photo,
    required this.nom,
    required this.proprietaire,
    this.contact,
    required this.code,
    required this.agent,
    this.localisation,
    required this.latitude,
    required this.longitude,
    required this.agentPrenom,
  });

  // Méthode pour sauvegarder dans Hive
  Future<void> saveMagasin(Box<Magasin> box) async {
    await box.put(id, this);

  }

 // Méthode pour récupérer le nom du magasin à partir de son ID
  Future<String?> getMagasinName(Box<Magasin> box, int magasin_id) async {
    // Chercher le magasin par son ID
    final magasin = box.get(magasin_id);
    if (magasin != null) {
      // Si le magasin existe, retourner son nom
      return magasin.nom;
    } else {
      // Si le magasin n'est pas trouvé, retourner null
      return null;
    }
  }

  // Méthode statique pour récupérer tous les magasins
  static List<Magasin> getAll(Box<Magasin> box) {
    return box.values.toList();
  }

    // Méthode pour trouver un magasin par son code
  static Magasin? findByCode(Box<Magasin> box, int code) {
    return box.values.firstWhere(
      (magasinsBox) => magasinsBox.code == code,
    );
  }

  // Méthode pour retourner le nom du magasin à partir de son code
static Future<String?> getMagasinNomByCode(Box<Magasin> box, int code) async {
  try {
    // Chercher le magasin par son code
    final magasin = box.values.firstWhere((magasinsBox) => magasinsBox.code == code);
    // Si le magasin existe, retourner son nom
    return magasin.nom;
    } catch (e) {
    // Gérer les exceptions et retourner null
    print('Erreur lors de la recherche du magasin: $e');
    return null;
  }
}


}



