import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart'; // Importer le package intl
import 'package:savonnerie_admin/database/commandes_model.dart';

class CommandeListWidget extends StatefulWidget {
  final int magasinCode;

  const CommandeListWidget({Key? key, required this.magasinCode}) : super(key: key);

  @override
  _CommandeListWidgetState createState() => _CommandeListWidgetState();
}

class _CommandeListWidgetState extends State<CommandeListWidget> {
  bool _showList = false;
  String _searchTerm = '';

  @override
  Widget build(BuildContext context) {
    final commandesBox = Hive.box<Commande>('commandesBox');
    final DateFormat formatter = DateFormat('EEEE, d MMMM y', 'fr_FR'); // Formater la date en français

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
Row(
  mainAxisAlignment: MainAxisAlignment.spaceBetween,
  children: [
    Expanded(
      child: const Text(
        'Liste des commandes du magasin',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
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
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: InputDecoration(
                labelText: 'Rechercher',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  _searchTerm = value.toLowerCase();
                });
              },
            ),
          ),
        Visibility(
          visible: _showList,
          child: ValueListenableBuilder(
            valueListenable: commandesBox.listenable(),
            builder: (context, Box<Commande> box, _) {
              final commandes = box.values
                  .where((commande) => commande.magasinCode == widget.magasinCode)
                  .where((commande) => _searchTerm.isEmpty || 
                        commande.id.toString().contains(_searchTerm) ||
                        formatter.format(DateTime.parse(commande.dateCommande)).toLowerCase().contains(_searchTerm) ||
                        commande.montant.toString().contains(_searchTerm) ||
                        (commande.estPaye ? 'oui' : 'non').contains(_searchTerm))
                  .toList()
                  ..sort((a, b) => b.id.compareTo(a.id)); // Trier par ordre décroissant de l'ID

              if (commandes.isEmpty) {
                return const Center(child: Text('Aucune commande trouvée.'));
              }

              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: commandes.length,
                itemBuilder: (context, index) {
                  final commande = commandes[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 8.0),
                    child: ListTile(
                      title: Text('Commande ID: ${commande.id}'),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Date: ${formatter.format(DateTime.parse(commande.dateCommande))}'), // Afficher la date formatée
                          Text('Montant: ${commande.montant} Ar'),
                          Text.rich(
                            TextSpan(
                              text: 'Payé: ',
                              children: [
                                TextSpan(
                                  text: commande.estPaye ? 'Oui' : 'Non',
                                  style: TextStyle(
                                    color: commande.estPaye ? Colors.green : Colors.red,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
