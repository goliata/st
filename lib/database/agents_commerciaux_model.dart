import 'package:hive/hive.dart';

part 'agents_commerciaux_model.g.dart'; // Nécessaire pour générer les adaptateurs Hive

@HiveType(typeId: 9) // Assurez-vous que chaque modèle a un typeId unique
class AgentsCommerciaux {
  @HiveField(0)
  final int id; // Identifiant unique de l'agent
  @HiveField(1)
  final String nom; // Nom de l'agent
  @HiveField(2)
  final String prenom; // Prénom de l'agent
  @HiveField(3)
  final String? contact; // Contact de l'agent (peut être null)
  @HiveField(4)
  final String motDePasse; // Mot de passe de l'agent

  AgentsCommerciaux({
    required this.id,
    required this.nom,
    required this.prenom,
    this.contact,
    required this.motDePasse,
  });

  // Factory pour convertir les données JSON en objet AgentsCommerciaux
  factory AgentsCommerciaux.fromJson(Map<String, dynamic> json) {
    return AgentsCommerciaux(
      id: json['id'] as int,
      nom: json['nom'] as String,
      prenom: json['prenom'] as String,
      contact: json['contact'] as String?,
      motDePasse: json['mot_de_passe'] as String,
    );
  }

  // Méthode pour convertir un objet AgentsCommerciaux en JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'prenom': prenom,
      'contact': contact,
      'mot_de_passe': motDePasse,
    };
  }

  // Sauvegarder un agent commercial dans Hive
  Future<void> saveAgent(Box<AgentsCommerciaux> box) async {
    await box.put(id, this);
  }

  // Récupérer tous les agents commerciaux
  static List<AgentsCommerciaux> getAll(Box<AgentsCommerciaux> box) {
    return box.values.toList();
  }

    // Récupérer le nom d'un agent commercial par son ID
  static String getNomById(Box<AgentsCommerciaux> box, int id) {
    final agent = box.get(id);
    return agent?.prenom ?? 'Inconnu';
  }
}
