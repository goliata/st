import 'package:flutter/material.dart';
import 'package:savonnerie_admin/screens/historique_deplacement_page.dart';

class ButtonWidget extends StatelessWidget {
  final int agentId;

  const ButtonWidget({Key? key, required this.agentId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: () {
        // Utilise Navigator.push pour naviguer vers HistoriqueDeplacementPage
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => HistoriqueDeplacementPage(agentId: agentId),
          ),
        );
      },
      icon: Icon(Icons.map),
      label: Text("Afficher les historiques d'activité et de déplacement"),
    );
  }
}
