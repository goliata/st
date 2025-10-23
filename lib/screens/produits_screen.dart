import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:savonnerie_admin/database/produits_model.dart';
import 'package:savonnerie_admin/database/version_model.dart';
import 'package:savonnerie_admin/widget/delete_product_modal.dart';
import 'package:savonnerie_admin/widget/edit_product_modal.dart';
import 'package:savonnerie_admin/widget/version_list_widget.dart';

class ProduitsPage extends StatefulWidget {
  const ProduitsPage({super.key});

  @override
  _ProduitsPageState createState() => _ProduitsPageState();
}

class _ProduitsPageState extends State<ProduitsPage> {
  late Box<Produits> produitsBox;
  late Box<Version> versionBox;
  List<Produits> produitsList = [];
  List<Produits> filteredList = [];
  TextEditingController searchController = TextEditingController();
  Produits? selectedProduit;

  int currentPage = 0;  // Page actuelle
  int itemsPerPage = 10; // Nombre d'éléments par page

  @override
  void initState() {
    versionBox = Hive.box<Version>('versionBox');
    super.initState();
    _initializeHive();
    searchController.addListener(_filterProducts);
  }

  // Initialisation de la boîte Hive pour les produits
  Future<void> _initializeHive() async {
    produitsBox = Hive.box<Produits>('produitsBox');
    produitsBox
        .listenable()
        .addListener(_onProductsChanged); // Écoute les changements
    _updateProductList(); // Met à jour la liste des produits au début
  }

  // Fonction pour mettre à jour la liste des produits
  void _updateProductList() {
    setState(() {
      produitsList = Produits.getAll(produitsBox);
      filteredList = produitsList;
    });
  }

  // Fonction de gestion des changements dans la boîte Hive
  void _onProductsChanged() {
    print('liste de produits modifé.');
    _updateProductList(); // Met à jour la liste des produits lorsqu'un changement est détecté
  }

  // Fonction de filtrage en fonction de la recherche
  void _filterProducts() {
    final query = searchController.text.toLowerCase();
    setState(() {
      filteredList = produitsList
          .where((produit) =>
              produit.nom.toLowerCase().contains(query) ||
              produit.code.toString().contains(query))
          .toList();
    });
  }

  // Récupérer la page actuelle des produits
List<Produits> _getProductsForCurrentPage() {
  int startIndex = currentPage * itemsPerPage;
  int endIndex = (currentPage + 1) * itemsPerPage;
  
  // Empêcher l'accès à des indices hors limites
  if (startIndex >= filteredList.length) {
    return [];
  }

  return filteredList.sublist(
    startIndex,
    endIndex > filteredList.length ? filteredList.length : endIndex,
  );
}

  @override
  void dispose() {
    searchController.removeListener(_filterProducts);
    searchController.dispose();
    produitsBox.listenable().removeListener(
        _onProductsChanged); // Retire l'écouteur à la destruction
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    int totalPages = (filteredList.length / itemsPerPage).ceil(); // Calcul du nombre total de pages

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.yellow, // Couleur de l'AppBar
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/logo.png', // Remplacez par le chemin de votre logo
              height: 40,
            ),
            const SizedBox(width: 8),
            const Text(
              'Liste des Produits',
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushNamed(
                context, '/home'); // Retour vers la page d'accueil
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(2.0),
        child: Column(
          children: [
            VersionWidget(versionBox: versionBox, produitBox: produitsBox),
            // Zone de recherche
            TextField(
              controller: searchController,
              decoration: const InputDecoration(
                labelText: 'Rechercher par nom ou code',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 2),
            // Liste paginée des produits
            Expanded(
              child: ListView.builder(
                itemCount: _getProductsForCurrentPage().length,
                itemBuilder: (context, index) {
                  final produit = _getProductsForCurrentPage()[index];
                  return Card(
                    elevation: 4.0,
                    margin: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Padding(
                      padding: const EdgeInsets.all(6.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Nom du produit
                          Text(
                            produit.nom,
                            style: const TextStyle(
                                fontSize: 14, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 2),
                          // Code du produit et poids
                          Text(
                            'Code: ${produit.code}  Poids: ${produit.poid} kg',
                            style: const TextStyle(fontSize: 12),
                          ),
                          const SizedBox(height: 4),
                          // Affichage des quatre tarifs
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _buildTarifColumn('Tarif 1', produit.tarif1),
                              _buildTarifColumn('Tarif 2', produit.tarif2),
                              _buildTarifColumn('Tarif 3', produit.tarif3),
                              _buildTarifColumn('Tarif 4', produit.tarif4),
                            ],
                          ),
                          const SizedBox(height: 4),
                          // Boutons Modifier et Supprimer
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              // Bouton Modifier
                              ElevatedButton(
                                onPressed: () {
                                  setState(() {
                                    selectedProduit =
                                        produit; // Met à jour le produit sélectionné
                                  });
                                  showDialog(
                                    context: context,
                                    builder: (context) => EditProductModal(
                                      produit: selectedProduit!,
                                      produitsBox: produitsBox,
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue, // Bleu
                                ),
                                child: const Icon(
                                  Icons.edit,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 16),
                              // Icône Supprimer
                              IconButton(
                                icon:
                                    const Icon(Icons.delete, color: Colors.red),
                                onPressed: () {
                                  showDialog(
                                    context: context,
                                    builder: (context) => DeleteProductModal(
                                      produit: produit,
                                      produitsBox: produitsBox,
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            // Pagination avec affichage dynamique du nombre de produits
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ElevatedButton(
                    onPressed: currentPage > 0
                        ? () {
                            setState(() {
                              currentPage--;
                            });
                          }
                        : null,
                    child: const Text('Précédent'),
                  ),
                  Text(
                    'Page ${currentPage + 1} de $totalPages (${filteredList.length} produits)',
                    style: const TextStyle(fontSize: 14),
                  ),
                  ElevatedButton(
                    onPressed: currentPage < totalPages - 1
                        ? () {
                            setState(() {
                              currentPage++;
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

  // Fonction pour construire chaque tarif avec mise en forme
  Widget _buildTarifColumn(String title, double tarif) {
    return Column(
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
        ),
        Text(
          '${tarif.toStringAsFixed(2)} Ar',
          style: const TextStyle(fontSize: 12, color: Colors.green),
        ),
      ],
    );
  }
}

