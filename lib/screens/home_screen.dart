import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:savonnerie_admin/database/agents_commerciaux_model.dart';
import 'package:savonnerie_admin/database/commandes_model.dart';
import 'package:savonnerie_admin/database/commandes_produits_model.dart';
import 'package:savonnerie_admin/database/data_collector.dart';
import 'package:savonnerie_admin/database/magasins_model.dart';
import 'package:savonnerie_admin/database/paiements_model.dart';
import 'package:savonnerie_admin/database/produits_model.dart';
import 'package:savonnerie_admin/database/prospection_model.dart';
import 'package:savonnerie_admin/database/veille_concurrentielle_model.dart';
import 'package:savonnerie_admin/database/visites_model.dart';
import 'package:savonnerie_admin/widget/stat_global.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Box<Commande>? commandesBox;
  Box<AgentsCommerciaux>? agentsBox;
  Box<Produits>? produitsBox;

  @override
  void initState() {
    super.initState();
    _initializeHive();
  }

  Future<void> _initializeHive() async {
    commandesBox = Hive.box<Commande>('commandesBox');
    agentsBox = Hive.box<AgentsCommerciaux>('agentsBox');
    produitsBox = Hive.box<Produits>('produitsBox');
  }

  void navigateTo(BuildContext context, String routeName) {
    Navigator.pushNamed(context, routeName);
  }

  Future clearAllHiveData() async {
    await Hive.box<Commande>('commandesBox').clear();
    await Hive.box<CommandesProduits>('commandesProduitsBox').clear();
    await Hive.box<Magasin>('magasinsBox').clear();
    await Hive.box<Paiement>('paiementsBox').clear();
    await Hive.box<Prospection>('prospectionsBox').clear();
    await Hive.box<VeilleConcurrentielle>('veillesConcurrentielleBox').clear();
    await Hive.box<Visites>('visitesBox').clear();
    await Hive.box<Produits>('produitsBox').clear();
    await Hive.box<AgentsCommerciaux>('agentsBox').clear();
    await restartPeriodicDataCollection();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        bool shouldExit = await showDialog(
              context: context,
              builder: (BuildContext context) {
                return AlertDialog(
                  title: const Text('Confirmer la sortie'),
                  content: const Text('Voulez-vous vraiment quitter l\'application ?'),
                  actions: <Widget>[
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: const Text('Non'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      child: const Text('Oui'),
                    ),
                  ],
                );
              },
            ) ??
            false;

        return shouldExit;
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: Colors.yellow,
          leading: PopupMenuButton<String>(
            icon: const Icon(Icons.menu),
            onSelected: (value) async {
              if (value == 'deconnexion') {
                await FlutterSecureStorage().delete(key: "password");
                await clearAllHiveData();
                Navigator.pushReplacementNamed(context, '/login');
              } else {
                navigateTo(context, value);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: '/commandes', child: ListTile(leading: Icon(Icons.shopping_cart), title: Text('Commandes'))),
              const PopupMenuItem(value: '/agents', child: ListTile(leading: Icon(Icons.person), title: Text('Agent'))),
              const PopupMenuItem(value: '/magasins', child: ListTile(leading: Icon(Icons.store), title: Text('Magasin'))),
              const PopupMenuItem(value: '/veille_concurrentielle', child: ListTile(leading: Icon(Icons.visibility), title: Text('Veille Concurrentielle'))),
              const PopupMenuItem(value: '/sondage', child: ListTile(leading: Icon(Icons.question_mark), title: Text('Sondage'))),
              const PopupMenuItem(value: '/message', child: ListTile(leading: Icon(Icons.notifications), title: Text('Messages'))),
              const PopupMenuItem(value: '/produits', child: ListTile(leading: Icon(Icons.list), title: Text('Produits'))),
              const PopupMenuDivider(),
              const PopupMenuItem(value: 'deconnexion', child: ListTile(leading: Icon(Icons.logout, color: Colors.red), title: Text('Déconnexion'))),
            ],
          ),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset('assets/logo.png', height: 40),
              const SizedBox(width: 8),
              const Text('Savonnerie Tropicale', style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          centerTitle: true,
        ),
        body: commandesBox == null || agentsBox == null || produitsBox == null
            ? const Center(child: CircularProgressIndicator())
            : Padding(
                padding: const EdgeInsets.all(16.0),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      StatistiquesGlobalesWidget(
                        commandesBox: commandesBox!,
                        agentsBox: agentsBox!,
                        produitsBox: produitsBox!,
                      ),
                      const SizedBox(height: 20),
                      Wrap(
                        spacing: 16,
                        runSpacing: 16,
                        alignment: WrapAlignment.center,
                        children: [
                          _buildMenuCard(context, icon: Icons.shopping_cart, title: 'Commandes', routeName: '/commandes'),
                          _buildMenuCard(context, icon: Icons.person, title: 'Agents', routeName: '/agents'),
                          _buildMenuCard(context, icon: Icons.store, title: 'Magasins', routeName: '/magasins'),
                          _buildMenuCard(context, icon: Icons.visibility, title: 'Veilles', routeName: '/veille_concurrentielle'),
                          _buildMenuCard(context, icon: Icons.question_mark, title: 'Sondage', routeName: '/sondage'),
                          _buildMenuCard(context, icon: Icons.notifications, title: 'Messages', routeName: '/message'),
                          _buildMenuCard(context, icon: Icons.list, title: 'Produits', routeName: '/produits'),
                          _buildMenuCard(context, icon: Icons.data_array, title: 'Données', routeName: '/donnees'),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildMenuCard(BuildContext context, {required IconData icon, required String title, required String routeName}) {
    return GestureDetector(
      onTap: () => navigateTo(context, routeName),
      child: Card(
        elevation: 4.0,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 40, color: const Color.fromARGB(255, 224, 135, 2)),
              const SizedBox(height: 8),
              Text(title, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}
