import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:savonnerie_admin/database/reponse_texte_model.dart';

class ReponsesWidget extends StatelessWidget {
  final int sondageId;

  const ReponsesWidget({required this.sondageId, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Utilisation de Hive.box directement
    final box = Hive.box<ReponseTexte>('reponsestextBox');
    print('Box ouverte, nombre de réponses dans la boîte: ${box.length}'); // Affiche la taille de la boîte

    if (!box.isOpen) {
      print('La boîte Hive n\'est pas ouverte.');
      return const Center(
        child: Text('Erreur : La boîte Hive n\'est pas ouverte.'),
      );
    }

    // Filtrage des réponses
    final filteredResponses = box.values
        .where((response) {
          print('Filtrage: réponse.sondage = ${response.sondage}, sondageId = $sondageId'); // Affiche les valeurs de la comparaison
          return response.sondage == sondageId;
        })
        .toList();

    print('Réponses filtrées: ${filteredResponses.length}'); // Affiche le nombre de réponses après filtrage

    if (filteredResponses.isEmpty) {
      return const Center(
        child: Text('Aucune réponse pour ce sondage.'),
      );
    }

    return CustomScrollView(
      slivers: [
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final response = filteredResponses[index];
              print('Réponse trouvée: ${response.agentPrenom}, Texte: ${response.texte ?? 'Aucun texte'}'); // Affiche la réponse en cours d'affichage

              return ListTile(
                title: Text('RP ${response.agentId} - ${response.agentPrenom}', style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(
                  response.texte ?? 'Aucun texte fourni.',
                  style: const TextStyle(color: Colors.black54),
                ),
                leading: CircleAvatar(
                  backgroundColor: Colors.blue,
                  child: Text(
                    response.agentPrenom[0].toUpperCase(),
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              );
            },
            childCount: filteredResponses.length,
          ),
        ),
      ],
    );
  }
}
