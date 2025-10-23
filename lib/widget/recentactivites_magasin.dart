import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart'; // Pour formater les dates
import 'package:savonnerie_admin/database/visites_model.dart';
import 'package:savonnerie_admin/database/paiements_model.dart';
import 'package:savonnerie_admin/database/commandes_model.dart';

class ActivitesListWidget extends StatefulWidget {
  final int magasinCode;

  const ActivitesListWidget({Key? key, required this.magasinCode}) : super(key: key);

  @override
  _ActivitesListWidgetState createState() => _ActivitesListWidgetState();
}

class _ActivitesListWidgetState extends State<ActivitesListWidget> {
  bool _showList = false;

  @override
  Widget build(BuildContext context) {
    final visitesBox = Hive.box<Visites>('visitesBox');
    final paiementsBox = Hive.box<Paiement>('paiementsBox');
    final commandesBox = Hive.box<Commande>('commandesBox');
    final DateFormat formatter = DateFormat('EEEE, d MMMM y, HH:mm', 'fr_FR');

    List<Map<String, dynamic>> _getLastActivities() {
      // Récupérer les visites
      final visites = visitesBox.values
          .where((visite) => visite.magasinCode == widget.magasinCode)
          .map((visite) => {
                'type': 'Visite',
                'date': visite.dateVisite,
                'details': 'Commentaire: ${visite.commentaires ?? "N/A"}',
              })
          .toList();

      // Récupérer les paiements
      final paiements = paiementsBox.values
          .where((paiement) => paiement.commandeId == widget.magasinCode)
          .map((paiement) => {
                'type': 'Paiement',
                'date': paiement.datePaiement,
                'details': 'Montant: ${paiement.montant} MGA',
              })
          .toList();

      // Récupérer les commandes
      final commandes = commandesBox.values
          .where((commande) => commande.magasinCode == widget.magasinCode)
          .map((commande) => {
                'type': 'Commande',
                'date': DateTime.parse(commande.dateCommande),
                'details': 'Montant: ${commande.montant} MGA, Poids: ${commande.poidTotal} kg',
              })
          .toList();

      // Combiner et trier toutes les activités par date décroissante
      final activites = [...visites, ...paiements, ...commandes];
      activites.sort((a, b) => (b['date'] as DateTime).compareTo(a['date'] as DateTime));

      // Limiter aux 5 dernières activités
      return activites.take(5).toList();
    }

    final lastActivities = _getLastActivities();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              '5 dernières activités',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  _showList = !_showList;
                });
              },
              child: Text(_showList ? 'Masquer la liste' : 'Afficher la liste'),
            ),
          ],
        ),
        if (_showList)
          Visibility(
            visible: _showList,
            child: lastActivities.isEmpty
                ? const Center(child: Text('Aucune activité trouvée.'))
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: lastActivities.length,
                    itemBuilder: (context, index) {
                      final activity = lastActivities[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 8.0),
                        child: ListTile(
                          title: Text('${activity['type']}'),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Date: ${formatter.format(activity['date'])}'),
                              Text('${activity['details']}'),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
      ],
    );
  }
}
