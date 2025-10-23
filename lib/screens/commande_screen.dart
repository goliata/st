import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart'; // Importer le package intl pour formater les dates
import 'package:savonnerie_admin/database/commandes_model.dart';
import 'package:savonnerie_admin/database/commandes_produits_model.dart';
import 'package:savonnerie_admin/database/agents_commerciaux_model.dart';
import 'package:savonnerie_admin/database/magasins_model.dart';
import 'package:savonnerie_admin/screens/magasin_detail.dart';
import 'package:http/http.dart' as http;
import 'package:savonnerie_admin/configs/configs.dart';
import 'package:savonnerie_admin/widget/commande_commentaire_widget.dart';

class CommandesPage extends StatefulWidget {
  const CommandesPage({super.key});

  @override
  State<CommandesPage> createState() => _CommandesPageState();
}

class _CommandesPageState extends State<CommandesPage> {
  late Box<Commande> commandesBox;
  late Box<CommandesProduits> produitsBox;
  late Box<AgentsCommerciaux> agentsBox;
  late Box<Magasin> magasinsBox;

  List<Commande> commandes = []; // Liste des commandes sans filtrage
  int _currentPage = 0; // Page actuelle
  final int _itemsPerPage = 10; // Nombre d'éléments par page

  @override
  void initState() {
    super.initState();
    commandesBox = Hive.box<Commande>('commandesBox');
    produitsBox = Hive.box<CommandesProduits>('commandesProduitsBox');
    agentsBox = Hive.box<AgentsCommerciaux>('agentsBox');
    magasinsBox = Hive.box<Magasin>('magasinsBox');

    // Charger initialement les commandes
    _loadCommandes();

    // Écouter les modifications dans la box
    commandesBox.watch().listen((event) {
      // Actualiser la liste des commandes à chaque changement
      _loadCommandes();
    });
  }

  void _loadCommandes() {
    // Ajuste la page courante si nécessaire
    if (_currentPage * _itemsPerPage >= commandesBox.length) {
      _currentPage = (commandesBox.length / _itemsPerPage).ceil() - 1;
      _currentPage =
          _currentPage < 0 ? 0 : _currentPage; // Gère les cas extrêmes
    }

    setState(() {
      commandes = commandesBox.values.toList()
        ..sort((a, b) => b.id.compareTo(a.id)); // Trie par ID décroissant
    });
  }

  // Méthode pour obtenir les commandes de la page actuelle
  List<Commande> _getCurrentPageItems() {
    final startIndex = _currentPage * _itemsPerPage;
    final endIndex = startIndex + _itemsPerPage;
    return commandes.sublist(
        startIndex, endIndex > commandes.length ? commandes.length : endIndex);
  }

  // Fonction pour mettre à jour le statut "traité"
  Future<void> _markAsProcessed(Commande commande) async {
    final confirmed = await _showConfirmationDialog(
      "Marquer comme traité",
      "Êtes-vous sûr de vouloir marquer cette commande comme traitée ?",
    );

    if (confirmed) {
      final response = await http.post(
        Uri.parse('${Configs.apiBaseUrl}/savonnerie/api/marquer_traiter.php'),
        body: jsonEncode({'commande_id': commande.id}),
      );
      if (response.statusCode == 200) {
        // Mise à jour locale
        setState(() {
          commande.traiter = true;
          commandesBox.put(commande.id, commande);
        });
        _showSuccessDialog("Commande marquée comme traitée avec succès.");
      } else {
        _showErrorDialog("Erreur lors du traitement de la commande.");
      }
    }
  }

  // Méthode pour afficher une boîte de dialogue de confirmation
  Future<bool> _showConfirmationDialog(String title, String content) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(title),
            content: Text(content),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text("Annuler"),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text("Confirmer"),
              ),
            ],
          ),
        ) ??
        false;
  }

  // Méthode pour afficher une boîte de dialogue de succès
  void _showSuccessDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Succès"),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  // Méthode pour afficher une boîte de dialogue d'erreur
  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Erreur"),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  Future<Map<String, String?>> infomagasin(int magasinCode) async {
    Magasin? magasin = Magasin.findByCode(magasinsBox, magasinCode);
    return {
      'nom': magasin?.nom, // Récupère le nom
      'localisation': magasin?.localisation, // Récupère la localisation
      'id': magasin?.id.toString(), // Récupère la localisation
    };
  }

  Future<String?> infoagent(int agentId) async {
    String agent = AgentsCommerciaux.getNomById(agentsBox, agentId);
    return agent;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.yellow,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/logo.png',
              height: 40,
            ),
            const SizedBox(width: 8),
            const Text(
              'Liste des Commandes',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushReplacementNamed(context, '/home');
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            const SizedBox(height: 8),
            _buildCommandesTable(),
            _buildPagination(),
          ],
        ),
      ),
    );
  }

  Widget _buildCommandesTable() {
    final DateFormat formatter = DateFormat('dd/MM/yy', 'fr_FR');

    return ValueListenableBuilder(
      valueListenable: commandesBox.listenable(),
      builder: (context, Box<Commande> box, _) {
        // Mettez à jour la liste des commandes ici
        commandes = box.values.toList()
          ..sort((a, b) => b.id.compareTo(a.id)); // Trie toujours les commandes

        // Ajuste la page courante si nécessaire
        if (_currentPage * _itemsPerPage >= commandes.length) {
          _currentPage = (commandes.length / _itemsPerPage).ceil() - 1;
          _currentPage =
              _currentPage < 0 ? 0 : _currentPage; // Gère les cas extrêmes
        }

        final currentPageItems = _getCurrentPageItems();

        return Expanded(
          child: ListView.builder(
            itemCount: currentPageItems.length,
            itemBuilder: (context, index) {
              final commande = currentPageItems[index];
              final produits = CommandesProduits.findByCommandeId(
                produitsBox,
                commande.id,
              );

              // Couleur du texte selon le statut
              Color textColor;
              if (commande.commentaire == "") {
                if (commande.traiter) {
                  textColor = Colors.green;
                } else {
                  textColor = const Color.fromARGB(255, 187, 168, 0);
                }
              } else {
                textColor = Colors.red;
              }

              final formattedDate =
                  formatter.format(DateTime.parse(commande.dateCommande));

              return Card(
                elevation: 2,
                margin: const EdgeInsets.symmetric(vertical: 4),
                child: ExpansionTile(
                  title: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: FutureBuilder<Map<String, String?>>(
                          future: infomagasin(commande.magasinCode),
                          builder: (context, magasinSnapshot) {
                            return FutureBuilder<String?>(
                              future: infoagent(commande.agent),
                              builder: (context, agentSnapshot) {
                                if (magasinSnapshot.connectionState ==
                                        ConnectionState.waiting ||
                                    agentSnapshot.connectionState ==
                                        ConnectionState.waiting) {
                                  return Text(
                                    '#${commande.id} - $formattedDate - Chargement...',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: textColor,
                                    ),
                                  );
                                } else if (magasinSnapshot.hasError ||
                                    agentSnapshot.hasError) {
                                  return Text(
                                    '#${commande.id} - $formattedDate - Erreur',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.red,
                                    ),
                                  );
                                } else {
                                  final magasinName =
                                      magasinSnapshot.data?['nom'] ?? "Inconnu";
                                  final localisation =
                                      magasinSnapshot.data?['localisation'] ??
                                          "Localisation inconnue";
                                  final agentName =
                                      agentSnapshot.data ?? "Inconnu";
                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '#${commande.id} - $formattedDate - $magasinName - RP $agentName',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: textColor,
                                        ),
                                      ),
                                      SizedBox(height: 8),
                                      Text(
                                        "Lieu de livraison : $localisation",
                                        style: TextStyle(
                                            fontStyle: FontStyle.italic),
                                      ),
                                    ],
                                  );
                                }
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  children: [
                    ...produits.map((produit) => ListTile(
                          title: Text('Produit: ${produit.nom} ( ${produit.produitCode} )'),
                          subtitle: Text('Quantité: ${produit.quantite}'),
                        )),
                    ListTile(
                      title: CommandeCommentaireWidget(commandeId: commande.id),
                    ),
                    ListTile(
                      title: Align(
                        alignment: Alignment.center,
                        child: ElevatedButton(
                          onPressed: () async {
                            // Récupère les informations du magasin de façon asynchrone
                            final magasinInfo =
                                await infomagasin(commande.magasinCode);

                            if (magasinInfo['id'] != null) {
                              // Navigue vers la page MagasinDetailPage avec l'ID du magasin
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => MagasinDetailPage(
                                    magasinId: int.parse(magasinInfo['id']!),
                                  ),
                                ),
                              );
                            } else {
                              // Gère le cas où l'ID est introuvable
                              _showErrorDialog(
                                  "Informations du magasin introuvables.");
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                          ),
                          child: const Text(
                            'Voir le magasin',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ),
                    if (!commande.traiter)
                      ListTile(
                        title: Align(
                          alignment: Alignment.center,
                          child: ElevatedButton(
                            onPressed: () => _markAsProcessed(commande),
                            style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.black),
                            child: const Text(
                              'Marqué comme traité',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildPagination() {
    final pageCount = (commandes.length / _itemsPerPage).ceil();

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          onPressed: _currentPage > 0
              ? () {
                  setState(() {
                    _currentPage--;
                  });
                }
              : null,
          icon: const Icon(Icons.arrow_back),
        ),
        Text('Page ${_currentPage + 1} sur $pageCount'),
        IconButton(
          onPressed: _currentPage < pageCount - 1
              ? () {
                  setState(() {
                    _currentPage++;
                  });
                }
              : null,
          icon: const Icon(Icons.arrow_forward),
        ),
      ],
    );
  }
}
