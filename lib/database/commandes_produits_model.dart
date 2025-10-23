import 'package:hive/hive.dart';

part 'commandes_produits_model.g.dart'; // Génération des adaptateurs Hive

@HiveType(typeId: 1) // Utilisez un ID différent de celui de la classe `Commande`
class CommandesProduits {
  @HiveField(0)
  final int id;
  @HiveField(1)
  final int commandeId;
  @HiveField(2)
  final int produitCode;
  @HiveField(3)
  final String nom;
  @HiveField(4)
  final int quantite;
  @HiveField(5)
  final double poidTotal;
  @HiveField(6)
  final double prixTotal;

  CommandesProduits({
    required this.id,
    required this.commandeId,
    required this.produitCode,
    required this.nom,
    required this.quantite,
    required this.poidTotal,
    required this.prixTotal,
  });

  // Méthode pour sauvegarder dans Hive
  Future<void> saveCommandeProduit(Box<CommandesProduits> box) async {
    await box.put(id, this);

  }

  // Méthode statique pour récupérer toutes les entrées liées à une commande
  static List<CommandesProduits> findByCommandeId(
      Box<CommandesProduits> box, int commandeId) {
    return box.values
        .where((entry) => entry.commandeId == commandeId)
        .toList();
  }
}
