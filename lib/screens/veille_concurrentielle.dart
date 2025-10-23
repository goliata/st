import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:savonnerie_admin/database/veille_concurrentielle_model.dart';
import 'package:savonnerie_admin/configs/configs.dart';
import 'package:savonnerie_admin/widget/photo_view.dart';

class VeilleConcurrentiellePage extends StatefulWidget {
  @override
  _VeilleConcurrentiellePageState createState() =>
      _VeilleConcurrentiellePageState();
}

class _VeilleConcurrentiellePageState extends State<VeilleConcurrentiellePage> {
  final TextEditingController _searchController = TextEditingController();
  int _currentPage = 0;
  static const int _itemsPerPage = 5; // Nombre d'éléments par page
  List<VeilleConcurrentielle> _allVeilles = [];
  List<VeilleConcurrentielle> _filteredVeilles = [];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    _loadVeilles();
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    String searchText = _searchController.text.toLowerCase();
    setState(() {
      _filteredVeilles = _allVeilles.where((veille) {
        return (veille.commentaires?.toLowerCase().contains(searchText) ?? false) ||
            (veille.magasinNom.toLowerCase().contains(searchText)) ||
            (veille.agentPrenom.toLowerCase().contains(searchText));
      }).toList();
      _filteredVeilles.sort((a, b) => b.date.compareTo(a.date)); // Trier par date
      _currentPage = 0; // Réinitialiser la pagination
    });
  }

  Future<void> _loadVeilles() async {
    if (Hive.isBoxOpen('veillesConcurrentielleBox')) {
      var veillesBox = Hive.box<VeilleConcurrentielle>('veillesConcurrentielleBox');
      setState(() {
        _allVeilles = veillesBox.values.toList();
        _allVeilles.sort((a, b) => b.date.compareTo(a.date)); // Trier par date
        _filteredVeilles = _allVeilles; // Initialiser le filtre
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    int totalPages = (_filteredVeilles.length / _itemsPerPage).ceil(); // Nombre total de pages

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.yellow,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset('assets/logo.png', height: 40),
            const SizedBox(width: 8),
            const Text(
              'Veille Concurrentielle',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pushNamed(context, '/home'),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            // Zone de recherche
            TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                labelText: 'Rechercher par commentaire, magasin ou agent',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 8),
            // Liste des éléments paginés
            Expanded(
              child: ListView.builder(
                itemCount: _getItemsForCurrentPage().length,
                itemBuilder: (context, index) {
                  var veille = _getItemsForCurrentPage()[index];
                  return ListTile(
                    leading: GestureDetector(
                      onTap: () {
                        if (veille.photo != null) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => FullScreenImageWidget(
                                imageUrl:
                                    '${Configs.apiBaseUrl}/savonnerie/veille/${veille.photo}',
                              ),
                            ),
                          );
                        }
                      },
                      child: veille.photo != null
                          ? CachedNetworkImage(
                              imageUrl:
                                  '${Configs.apiBaseUrl}/savonnerie/veille/${veille.photo}',
                              placeholder: (context, url) =>
                                  CircularProgressIndicator(),
                              errorWidget: (context, url, error) =>
                                  Icon(Icons.error),
                              width: 100,
                              height: 100,
                              fit: BoxFit.cover,
                            )
                          : Icon(Icons.photo, size: 100, color: Colors.grey),
                    ),
                    title: Text(
                        'Magasin: ${veille.magasinCode} - ${veille.magasinNom}'),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            'Date: ${DateFormat.yMMMMd('fr_FR').format(veille.date)}'),
                        Text('Commentaires: ${veille.commentaires ?? 'Aucun'}'),
                        Text(
                            'Agent: RP ${veille.agent} - ${veille.agentPrenom}'),
                      ],
                    ),
                  );
                },
              ),
            ),
            // Contrôles de pagination avec affichage dynamique
            if (_filteredVeilles.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ElevatedButton(
                      onPressed: _currentPage > 0
                          ? () {
                              setState(() {
                                _currentPage--;
                              });
                            }
                          : null,
                      child: const Text('Précédent'),
                    ),
                    Text(
                      'Page ${_currentPage + 1} de $totalPages (${_filteredVeilles.length} veilles)',
                      style: const TextStyle(fontSize: 14),
                    ),
                    ElevatedButton(
                      onPressed: _currentPage < totalPages - 1
                          ? () {
                              setState(() {
                                _currentPage++;
                              });
                            }
                          : null,
                      child: const Text('Suivant'),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  List<VeilleConcurrentielle> _getItemsForCurrentPage() {
    int startIndex = _currentPage * _itemsPerPage;
    int endIndex = (_currentPage + 1) * _itemsPerPage;
    return _filteredVeilles.sublist(
      startIndex,
      endIndex > _filteredVeilles.length ? _filteredVeilles.length : endIndex,
    );
  }
}

