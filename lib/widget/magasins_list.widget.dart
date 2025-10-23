import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:savonnerie_admin/database/magasins_model.dart';
import 'package:savonnerie_admin/configs/configs.dart';
import 'package:savonnerie_admin/database/agents_commerciaux_model.dart';
import 'package:savonnerie_admin/screens/magasin_detail.dart';

class MagasinListWidget extends StatefulWidget {
  const MagasinListWidget({super.key});

  @override
  _MagasinListWidgetState createState() => _MagasinListWidgetState();
}

class _MagasinListWidgetState extends State<MagasinListWidget> {
  String _searchTerm = '';

  @override
  Widget build(BuildContext context) {
    final magasinsBox = Hive.box<Magasin>('magasinsBox');
    final agentsBox = Hive.box<AgentsCommerciaux>('agentsBox');

    return Column(
      children: [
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
        Expanded(
          child: ValueListenableBuilder(
            valueListenable: magasinsBox.listenable(),
            builder: (context, Box<Magasin> box, _) {
              if (box.isEmpty) {
                return const Center(child: Text('Aucun magasin trouvé.'));
              }

              final magasins = box.values.toList().where((magasin) {
                final agent = agentsBox.get(magasin.agent);
                return magasin.nom.toLowerCase().contains(_searchTerm) ||
                    (magasin.proprietaire
                        .toLowerCase()
                        .contains(_searchTerm)) ||
                    magasin.code.toString().contains(_searchTerm) ||
                    magasin.contact.toString().contains(_searchTerm) ||
                    (magasin.localisation ?? '')
                        .toLowerCase()
                        .contains(_searchTerm) ||
                    (agent?.nom.toLowerCase().contains(_searchTerm) ?? false) ||
                    (agent?.prenom.toLowerCase().contains(_searchTerm) ??
                        false);
              }).toList();

              return ListView.builder(
                itemCount: magasins.length,
                itemBuilder: (context, index) {
                  final magasin = magasins[index];
                  final agent = agentsBox.get(magasin.agent);

                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 8.0),
                    child: ListTile(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                MagasinDetailPage(magasinId: magasin.id),
                          ),
                        );
                      },
                      leading: Image.network(
                        '${Configs.apiBaseUrl}/savonnerie/magasin/${magasin.photo}', // Placeholder si pas de photo
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                      ),
                      title: Text(magasin.nom,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Propriétaire: ${magasin.proprietaire}'),
                          Text('Code: ${magasin.code}'),
                          Text('Contact: 0${magasin.contact ?? "N/A"}'),
                          Text(
                              'RP: ${agent?.prenom ?? "N/A"} ${agent?.id ?? ""}'),
                          Text(
                              'Localisation: ${magasin.localisation ?? "N/A"}'),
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
