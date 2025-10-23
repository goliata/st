import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:savonnerie_admin/database/agents_commerciaux_model.dart';
import 'package:savonnerie_admin/database/commandes_model.dart';
import 'package:savonnerie_admin/database/commandes_produits_model.dart';
import 'package:savonnerie_admin/database/data_collector.dart';
import 'package:savonnerie_admin/database/historique_activite_model.dart';
import 'package:savonnerie_admin/database/magasins_model.dart';
import 'package:savonnerie_admin/database/paiements_model.dart';
import 'package:savonnerie_admin/database/produits_model.dart';
import 'package:savonnerie_admin/database/prospection_model.dart';
import 'package:savonnerie_admin/database/reponse_image_model.dart';
import 'package:savonnerie_admin/database/reponse_localisation_model.dart';
import 'package:savonnerie_admin/database/reponse_texte_model.dart';
import 'package:savonnerie_admin/database/sondages_model.dart';
import 'package:savonnerie_admin/database/veille_concurrentielle_model.dart';
import 'package:savonnerie_admin/database/version_model.dart';
import 'package:savonnerie_admin/database/visites_model.dart';
import 'package:savonnerie_admin/screens/donnees_page.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/commande_screen.dart';
import 'screens/magasin_screen.dart';
import 'screens/message_screen.dart';
import 'screens/produits_screen.dart';
import 'screens/sondage_screen.dart';
import 'screens/veille_concurrentielle.dart';
import 'screens/agents_page.dart';
import 'package:intl/intl.dart';
final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();


void main() async {
  // Générer un numéro de version unique basé sur le timestamp
  final currentVersion = DateFormat('yyyyMMddHHmmss').format(DateTime.now());

  // Vérifier et mettre à jour la table Hive si nécessaire
  await checkAndUpdateHiveVersion(currentVersion);

  // Initialiser Hive
  await Hive.initFlutter();

  // Enregistrer les adaptateurs Hive
  Hive.registerAdapter(CommandeAdapter());
  Hive.registerAdapter(CommandesProduitsAdapter());
  Hive.registerAdapter(MagasinAdapter());
  Hive.registerAdapter(PaiementAdapter());
  Hive.registerAdapter(ProspectionAdapter());
  Hive.registerAdapter(VeilleConcurrentielleAdapter());
  Hive.registerAdapter(VisitesAdapter());
  Hive.registerAdapter(ProduitsAdapter());
  Hive.registerAdapter(AgentsCommerciauxAdapter());
  Hive.registerAdapter(HistoriqueActiviteAdapter());
  Hive.registerAdapter(SondagesAdapter());
  Hive.registerAdapter(ReponseTexteAdapter());
  Hive.registerAdapter(ReponseImageAdapter());
  Hive.registerAdapter(ReponseLocalisationAdapter());
  Hive.registerAdapter(VersionAdapter());

  // Ouvrir les boîtes Hive
  await Hive.openBox<Commande>('commandesBox');
  await Hive.openBox<CommandesProduits>('commandesProduitsBox');
  await Hive.openBox<Magasin>('magasinsBox');
  await Hive.openBox<Paiement>('paiementsBox');
  await Hive.openBox<Prospection>('prospectionsBox');
  await Hive.openBox<VeilleConcurrentielle>('veillesConcurrentielleBox');
  await Hive.openBox<Visites>('visitesBox');
  await Hive.openBox<Produits>('produitsBox');
  await Hive.openBox<AgentsCommerciaux>('agentsBox');
  await Hive.openBox<HistoriqueActivite>('activitesBox');
  await Hive.openBox<Sondages>('sondagesBox');
  await Hive.openBox<ReponseTexte>('reponsestextBox');
  await Hive.openBox<ReponseImage>('reponsesimageBox');
  await Hive.openBox<ReponseLocalisation>('reponseslocalisationBox');
  await Hive.openBox<Version>('versionBox');

  startPeriodicDataCollection();
  runApp(const MyApp());
}

Future<void> checkAndUpdateHiveVersion(String currentVersion) async {
  // Vérifier si la version est déjà stockée
  final storedVersion = await _secureStorage.read(key: 'hive_version');

  // Si la version n'est pas stockée, considérer que c'est une nouvelle installation
  if (storedVersion == null) {
    // Supprimer la table Hive actuelle
    await Hive.deleteFromDisk();

    // Recharger la table Hive
    await Hive.initFlutter();
  } else {
    // Comparer avec la version stockée
    if (storedVersion != currentVersion) {
      // Supprimer la table Hive actuelle
      await Hive.deleteFromDisk();

      // Recharger la table Hive
      await Hive.initFlutter();
    }
  }

  // Stocker la nouvelle version
  await _secureStorage.write(key: 'hive_version', value: currentVersion);
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Savonnerie Tropicale - Admin',
      localizationsDelegates: [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: [
        Locale('fr', ''), // Français
      ],
      theme: ThemeData(primarySwatch: Colors.green),
      initialRoute: '/',
      onGenerateRoute: (settings) => _onGenerateRoute(settings),
      navigatorObservers: [AuthGuard()],
    );
  }

  Route<dynamic> _onGenerateRoute(RouteSettings settings) {
    WidgetBuilder builder;
    switch (settings.name) {
      case '/':
        builder = (context) => SplashScreen(); // Page initiale
        break;
      case '/login':
        builder = (context) => LoginScreen();
        break;
      case '/home':
        builder = (context) =>  HomeScreen();
        break;
      case '/commandes':
        builder = (context) =>  CommandesPage();
        break;
      case '/magasins':
        builder = (context) => MagasinScreen();
        break;
      case '/agents':
        builder = (context) => AgentsListPage();
        break;
      case '/veille_concurrentielle':
        builder = (context) => VeilleConcurrentiellePage();
        break;
      case '/message':
        builder = (context) => MessagePage();
        break;
      case '/sondage':
        builder = (context) => SondagePage();
        break;
      case '/produits':
        builder = (context) => ProduitsPage();
        break;
      case '/donnees':
        builder = (context) => DonneesPage();
        break;
      default:
        builder = (context) => LoginScreen(); // Par défaut
    }
    return MaterialPageRoute(builder: builder, settings: settings);
  }
}

class AuthGuard extends NavigatorObserver {
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  Future<bool> _isAuthenticated() async {
    final password = await _secureStorage.read(key: 'password');
    return password != null;
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) async {
    super.didPush(route, previousRoute);

    // Vérifie l'authentification pour les routes protégées
    final isAuthenticated = await _isAuthenticated();
    final isPublicRoute = route.settings.name == '/login';

    if (!isAuthenticated && !isPublicRoute) {
      navigator?.pushNamedAndRemoveUntil('/login', (route) => false);
    }
  }
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _checkAuth(context),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        return const SizedBox.shrink(); // Écran vide temporaire
      },
    );
  }

  Future<bool> _checkAuth(BuildContext context) async {
    final FlutterSecureStorage secureStorage = const FlutterSecureStorage();
    final password = await secureStorage.read(key: 'password');
    if (password != null) {
      Navigator.pushReplacementNamed(context, '/home');
      return true;
    } else {
      Navigator.pushReplacementNamed(context, '/login');
      return false;
    }
  }
}
