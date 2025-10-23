import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:savonnerie_admin/configs/configs.dart';

import 'package:savonnerie_admin/database/agents_commerciaux_model.dart';

Future<void> modifierAgent(
  BuildContext context,
  GlobalKey<FormState> formKey,
  AgentsCommerciaux agent,
  Box<AgentsCommerciaux> agentsBox,
  String nom,
  String prenom,
  String contact,
  String motDePasse,
) async {
  if (formKey.currentState!.validate()) {
    // Prépare les données à envoyer à l'API
    final Map<String, dynamic> data = {
      'id': agent.id,
      'nom': nom,
      'prenom': prenom,
      'contact': contact,
      'motDePasse': motDePasse,
    };

    try {
      // Envoie la requête HTTP
      final response = await http.post(
        Uri.parse('${Configs.apiBaseUrl}/savonnerie/api/modifier_agent.php'), // Remplacez par votre URL
        headers: {'Content-Type': 'application/json'},
        body: json.encode(data),
      );

      // Vérifie la réponse
      if (response.statusCode == 200) {
        final responseBody = json.decode(response.body);
        if (responseBody['success'] == true) {
          // Crée un nouvel agent avec les données modifiées
          final updatedAgent = AgentsCommerciaux(
            id: agent.id,
            nom: nom,
            prenom: prenom,
            contact: contact,
            motDePasse: motDePasse,
          );

          // Enregistre les modifications localement
          await updatedAgent.saveAgent(agentsBox);

          // Affiche une notification de succès
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Agent modifié avec succès')),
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
}
