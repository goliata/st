import 'package:hive/hive.dart';

part 'commandes_model.g.dart';  // Ceci génère un fichier avec les adaptateurs nécessaires

@HiveType(typeId: 0)
class Commande {
  @HiveField(0)
  final int id;
  @HiveField(1)
  final int magasinCode;
  @HiveField(2)
  final String dateCommande;
  @HiveField(3)
  final int agent;
  @HiveField(4)
  final double montant;
  @HiveField(5)
  late bool estPaye;
  @HiveField(6)
  late bool traiter;
  @HiveField(7)
  late String commentaire;
  @HiveField(8)
  final String magasinNom;
  @HiveField(9)
  final String agentPrenom;
  @HiveField(10)
  final double poidTotal;

  Commande({
    required this.id,
    required this.magasinCode,
    required this.dateCommande,
    required this.agent,
    required this.montant,
    required this.estPaye,
    required this.traiter,
    required this.commentaire,
    required this.magasinNom,
    required this.agentPrenom,
    required this.poidTotal,
  });

    // La méthode save() pour sauvegarder ou mettre à jour l'objet dans Hive
Future<void> saveCommande(Box<Commande> box) async {
  if (box.containsKey(id)) {
    // Si la commande existe déjà dans la box
    final existingCommande = box.get(id);
    if (existingCommande != null) {
      bool isUpdated = false;

      // Comparer et mettre à jour uniquement si différent
      if (existingCommande.estPaye != estPaye) {
        existingCommande.estPaye = estPaye;
        isUpdated = true;
      }

      if (existingCommande.traiter != traiter) {
        existingCommande.traiter = traiter;
        isUpdated = true;
      }

      if (commentaire.isNotEmpty && existingCommande.commentaire != commentaire) {
        existingCommande.commentaire = commentaire;
        isUpdated = true;
      }

      // Sauvegarder uniquement si au moins un champ a changé
      if (isUpdated) {
        await box.put(id, existingCommande);
      } else {
      }
    }
  } else {
    // Si la commande n'existe pas, on l'ajoute
    await box.put(id, this);
  }
}

}
