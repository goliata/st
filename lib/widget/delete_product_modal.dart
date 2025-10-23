import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:savonnerie_admin/database/produits_model.dart';
import 'package:http/http.dart' as http;
import 'package:savonnerie_admin/configs/configs.dart';

class DeleteProductModal extends StatelessWidget {
  final Produits produit;
  final Box<Produits> produitsBox;

  const DeleteProductModal({
    super.key,
    required this.produit,
    required this.produitsBox,
  });

  // Fonction pour supprimer un produit via l'API
  Future<bool> _deleteProduct() async {
    try {
      final response = await http.post(
        Uri.parse('${Configs.apiBaseUrl}/savonnerie/api/supprimer_produit.php'),
        body: jsonEncode({'id': produit.id}),
      );

      final data = jsonDecode(response.body);
      if (data['success'] == true) {
        // Suppression du produit localement
        await produitsBox.delete(produit.id);
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // Fonction pour afficher un modal de confirmation
  Future<bool> _showConfirmationModal(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: const Text('Confirmation'),
              content: const Text('Voulez-vous vraiment supprimer ce produit ?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Annuler'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Confirmer'),
                ),
              ],
            );
          },
        ) ??
        false;
  }

 // Fonction pour afficher un modal de succès
void _showSuccessModal(BuildContext context) {
  showDialog(
    context: context,
    barrierDismissible: false, // Désactive la fermeture en cliquant en dehors
    builder: (context) {
      return AlertDialog(
        title: const Text('Succès'),
        content: const Text('Produit supprimé avec succès.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Ferme ce modal
              Navigator.pop(context); // Ferme le modal principal
            },
            child: const Text('OK'),
          ),
        ],
      );
    },
  );
}

// Fonction pour afficher un modal d'erreur
void _showErrorModal(BuildContext context) {
  showDialog(
    context: context,
    barrierDismissible: false, // Désactive la fermeture en cliquant en dehors
    builder: (context) {
      return AlertDialog(
        title: const Text('Erreur'),
        content: const Text('Une erreur est survenue. Veuillez réessayer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), // Ferme ce modal uniquement
            child: const Text('OK'),
          ),
        ],
      );
    },
  );
}


  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Supprimer un produit'),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Voulez-vous vraiment supprimer ce produit ?',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Text('Nom : ${produit.nom}'),
            Text('Code : ${produit.code}'),
            Text('Poids : ${produit.poid} kg'),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                  ),
                  child: const Text('Annuler', style: TextStyle(color: Colors.white)),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final confirmed = await _showConfirmationModal(context);
                    if (confirmed) {
                      final success = await _deleteProduct();
                      if (success) {
                        _showSuccessModal(context);
                      } else {
                        _showErrorModal(context);
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                  ),
                  child: const Text('Supprimer', style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
