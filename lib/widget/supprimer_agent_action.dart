import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:savonnerie_admin/configs/configs.dart';
import 'package:savonnerie_admin/database/agents_commerciaux_model.dart';

Future<void> supprimerAgent(
  BuildContext context,
  int agentId,
  Box<AgentsCommerciaux> agentsBox,
) async {
  try {
    bool confirmDelete = await _showConfirmationDialog(context);

    if (!confirmDelete) return;

    // Envoie la requête HTTP à l'API de suppression
    final response = await http.post(
      Uri.parse('${Configs.apiBaseUrl}/savonnerie/api/supprimer_agent.php'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'id': agentId}),
    );

    final responseBody = json.decode(response.body);
    print(responseBody.toString());
    if (response.statusCode == 200) {
      if (responseBody['success'] == true) {
        // Supprime l'agent localement
        await agentsBox.delete(agentId);

        // Affiche une notification de succès
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Agent supprimé avec succès')),
        );

        // Ferme le modal
        Navigator.pop(context);
      } else {
        // Affiche un message d'erreur
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur : ${responseBody['message']}')),
        );
      }
    } else {
      // Affiche un message si le code HTTP n'est pas 200
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erreur réseau, veuillez réessayer.')),
      );
    }
  } catch (e) {
    // Gère les erreurs de requête
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Erreur : $e')),
    );
  }
}

Future<bool> _showConfirmationDialog(BuildContext context) async {
  return await showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Confirmer la suppression'),
      content: const Text('Êtes-vous sûr de vouloir supprimer cet agent ?'),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context, false);
          },
          child: const Text('Annuler'),
        ),
        TextButton(
          onPressed: () {
            Navigator.pop(context, true);
          },
          child: const Text('Supprimer'),
        ),
      ],
    ),
  ) ?? false;
}
