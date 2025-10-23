import 'package:hive/hive.dart';

part 'paiements_model.g.dart'; // Nécessaire pour générer les adaptateurs Hive

@HiveType(typeId: 4) // Assurez-vous que chaque modèle a un typeId unique
class Paiement {
  @HiveField(0)
  final int idPaiement; // Identifiant unique du paiement
  @HiveField(1)
  final int commandeId; // Référence à une commande
  @HiveField(2)
  final int montant; // Montant du paiement
  @HiveField(3)
  final DateTime datePaiement; // Date du paiement
  @HiveField(4)
  final String? commentaire; // Commentaire associé au paiement (facultatif)
  @HiveField(5)
  final int? agentId; // Commentaire associé au paiement (facultatif)

  Paiement({
    required this.idPaiement,
    required this.commandeId,
    required this.montant,
    required this.datePaiement,
    this.commentaire,
    this.agentId,
  });

  // Méthode pour sauvegarder le paiement dans Hive
  Future<void> savePaiement(Box<Paiement> box) async {
    await box.put(idPaiement, this);

  }

  // Méthode statique pour récupérer tous les paiements
  static List<Paiement> getAll(Box<Paiement> box) {
    return box.values.toList();
  }

  // Méthode statique pour récupérer un paiement spécifique par ID
  static Paiement? getById(Box<Paiement> box, int idPaiement) {
    return box.get(idPaiement);
  }
}
