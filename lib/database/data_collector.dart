import 'dart:async';
import 'dart:convert';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import 'package:savonnerie_admin/configs/configs.dart';
import 'package:savonnerie_admin/database/agents_commerciaux_model.dart';
import 'package:savonnerie_admin/database/commandes_model.dart';
import 'package:savonnerie_admin/database/commandes_produits_model.dart';
import 'package:savonnerie_admin/database/historique_activite_model.dart';
import 'package:savonnerie_admin/database/paiements_model.dart';
import 'package:savonnerie_admin/database/produits_model.dart';
import 'package:savonnerie_admin/database/prospection_model.dart';
import 'package:savonnerie_admin/database/reponse_image_model.dart';
import 'package:savonnerie_admin/database/reponse_localisation_model.dart';
import 'package:savonnerie_admin/database/reponse_texte_model.dart';
import 'package:savonnerie_admin/database/sondages_model.dart';
import 'package:savonnerie_admin/database/veille_concurrentielle_model.dart';
import 'package:savonnerie_admin/database/magasins_model.dart';
import 'package:savonnerie_admin/database/version_model.dart';
import 'package:savonnerie_admin/database/visites_model.dart';
import 'package:savonnerie_admin/service/sharedpreferencehelper.dart';

final SharedPreferencesHelper _prefsHelper = SharedPreferencesHelper();

Timer? _timer;

Future startPeriodicDataCollection() async {
  // Éviter de créer plusieurs timers
  if (_timer != null && _timer!.isActive) {
    return;
  }

  // Ouvrir les boxes Hive si nécessaire
  final commandesBox = Hive.box<Commande>('commandesBox');

  // Appel initial immédiat de l'API
  await _fetchDataFromApi(commandesBox);

  // Configuration du timer périodique
  _timer = Timer.periodic(const Duration(minutes: 1), (timer) async {
    await _fetchDataFromApi(commandesBox);
  });
}

// Fonction pour arrêter la collecte périodique
Future stopPeriodicDataCollection() async {
  if (_timer != null) {
    print("Arrêt de la collecte périodique.");
    _timer!.cancel();
    _timer = null;
  } else {}
}

// Exemple pour arrêter et redémarrer
Future restartPeriodicDataCollection() async {
  await stopPeriodicDataCollection();
  startPeriodicDataCollection();
}

Future _fetchDataFromApi(Box<Commande> commandesBox) async {
  final commandesProduitsBox =
      Hive.box<CommandesProduits>('commandesProduitsBox');
  final magasinsBox = Hive.box<Magasin>('magasinsBox');
  final paiementsBox = Hive.box<Paiement>('paiementsBox');
  final prospectionsBox = Hive.box<Prospection>('prospectionsBox');
  final veillesConcurrentielleBox =
      Hive.box<VeilleConcurrentielle>('veillesConcurrentielleBox');
  final visitesBox = Hive.box<Visites>('visitesBox');
  final produitsBox = Hive.box<Produits>('produitsBox');
  final agentsBox = Hive.box<AgentsCommerciaux>('agentsBox');
  final activitesBox = Hive.box<HistoriqueActivite>('activitesBox');
  final sondagesBox = Hive.box<Sondages>('sondagesBox');
  final reponsestextBox = Hive.box<ReponseTexte>('reponsestextBox');
  final reponsesimageBox = Hive.box<ReponseImage>('reponsesimageBox');
  final reponseslocalisationBox =
      Hive.box<ReponseLocalisation>('reponseslocalisationBox');
  final versionBox = Hive.box<Version>('versionBox');

  // Récupérer le dernier ID disponible
  final lastCommandesProduitsId =
      getLastCommandeProduitId(commandesProduitsBox);
  final lastmagasinId = getLastMagasinId(magasinsBox);
  final lastpaiementId = getLastPaiementId(paiementsBox);
  final lastprospectionId = getLastProspectionId(prospectionsBox);
  final lastveilleconcurrentielleId =
      getLastVeilleId(veillesConcurrentielleBox);
  final lastvisiteId = getLastVisiteId(visitesBox);
  final lastproduitId = getLastProduitId(produitsBox);
  final lastagentId = getLastAgentId(agentsBox);
  final lastactivitesId = getLastActivitesId(activitesBox);
  final lastsondagesId = getLastSondagesId(sondagesBox);
  final lastreponsestextId = getLastReponsesTextId(reponsestextBox);
  final lastreponsesimageId = getLastReponsesImageId(reponsesimageBox);
  final lastreponseslocalisationId =
      getLastReponsesLocalisationId(reponseslocalisationBox);
  final lastversion = getLastVersion(versionBox);

  try {
    // Ajouter le dernier ID comme paramètre de requête
    final response = await http.get(
      Uri.parse(
          '${Configs.apiBaseUrl}/savonnerie/api/datacollect.php?last_commandes_produits_id=$lastCommandesProduitsId&last_magasin_id=$lastmagasinId&last_paiement_id=$lastpaiementId&last_prospection_id=$lastprospectionId&veille_concurrentielle_id=$lastveilleconcurrentielleId&last_visit_id=$lastvisiteId&last_produit_id=$lastproduitId&last_agent_id=$lastagentId&last_activites_id=$lastactivitesId&last_sondages_id=$lastsondagesId&last_reponsestext_id=$lastreponsestextId&last_responsesimage_id=$lastreponsesimageId&last_responseslocalisation_id=$lastreponseslocalisationId&last_version=$lastversion'),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      // Sauvegarder les commandes
      final commandesData = data['commandes'] as List;
      for (var commandeJson in commandesData) {
        final commande = Commande(
            id: commandeJson['id'],
            magasinCode: commandeJson['magasin_code'],
            dateCommande: commandeJson['date_commande'],
            agent: commandeJson['agent'],
            montant: double.parse(commandeJson['montant']),
            estPaye: commandeJson['est_paye'] == 1,
            traiter: commandeJson['traiter'] == 1,
            commentaire: commandeJson['commentaire'] ?? "",
            magasinNom: commandeJson['magasin_nom'] ?? "",
            agentPrenom: commandeJson['agent_prenom'] ?? "",
            poidTotal: commandeJson['poid_total'] != null
                ? double.parse(commandeJson['poid_total'].toString())
                : 0.0);
        await commande.saveCommande(commandesBox);
      }
      print('commande OK');
      // Enregistrer les produits associés
      final commandesproduitsData = data['commandes_produits'] as List;
      for (var produitJson in commandesproduitsData) {
        final produit = CommandesProduits(
          id: produitJson['id'],
          commandeId: produitJson['commande_id'],
          produitCode: produitJson['produit_code'],
          nom: produitJson['nom'] ?? "",
          quantite: produitJson['quantite'],
          poidTotal: produitJson['poid_total'] != null
              ? double.parse(produitJson['poid_total'])
              : 0.0,
          prixTotal: produitJson['prix_total'] != null
              ? double.parse(produitJson['prix_total'])
              : 0.0,
        );
        await produit.saveCommandeProduit(commandesProduitsBox);
      }
      print('commandeProduit OK');

      // Enregistrer les magasins
      final magasinsData = data['magasins'] as List;
      for (var magasinJson in magasinsData) {
        final magasin = Magasin(
          id: magasinJson['id'],
          photo: magasinJson['photo'],
          nom: magasinJson['nom'],
          proprietaire: magasinJson['proprietaire'],
          contact: magasinJson['contact'],
          code: magasinJson['code'],
          agent: magasinJson['agent'],
          localisation: magasinJson['localisation'],
          latitude: double.parse(magasinJson['latitude'].toString()),
          longitude: double.parse(magasinJson['longitude'].toString()),
          agentPrenom: magasinJson['agent_prenom'] ?? "",
        );
        await magasin.saveMagasin(magasinsBox);
      }
      print('magasin OK');

      // Enregistrer les paiements
      final paiementsData = data['paiements'] as List;
      for (var paiementJson in paiementsData) {
        final paiement = Paiement(
          idPaiement: paiementJson['id_paiement'],
          commandeId: paiementJson['commande_id'],
          montant: paiementJson['montant'],
          datePaiement: DateTime.parse(paiementJson['date_paiement']),
          commentaire: paiementJson['commentaire'],
          agentId: paiementJson['agent_id'],
        );
        await paiement.savePaiement(paiementsBox);
      }
      print('paiements OK');

      // Enregistrer les prospections
      final prospectionsData = data['prospections'] as List;
      for (var prospectionJson in prospectionsData) {
        final prospection = Prospection(
          id: prospectionJson['id'] as int,
          magasinCode: prospectionJson['magasin_code'] as int,
          date: DateTime.parse(prospectionJson['date']),
          prochaineVisite: prospectionJson['prochaine_visite'] != null
              ? DateTime.parse(prospectionJson['prochaine_visite'])
              : null,
          rdv: prospectionJson['rdv'] != null
              ? DateTime.parse(prospectionJson['rdv'])
              : null,
          commentaires: prospectionJson['commentaires'] as String?,
          agentId: prospectionJson['agent_id'] as int,
        );
        await prospection.saveProspection(prospectionsBox);
      }
      print('prospection OK');

      // Enregistrer les veilles concurrentielles
      final veillesData = data['veille_concurrentielle'] as List;
      for (var veilleJson in veillesData) {
        final veille = VeilleConcurrentielle(
          id: veilleJson['id'] as int,
          magasinCode: veilleJson['magasin_code'] as int,
          date: DateTime.parse(veilleJson['date']),
          photo: veilleJson['photo'] as String?,
          commentaires: veilleJson['commentaires'] as String?,
          agent: veilleJson['agent'] as int,
          agentPrenom: veilleJson['agent_prenom'] as String,
          magasinNom: veilleJson['magasin_nom'] as String,
        );
        await veille.saveVeilleConcurrentielle(veillesConcurrentielleBox);
      }
      print('veille OK');

      // Enregistrer les visites
      final visitesData = data['visites'] as List;
      if (visitesData.isNotEmpty) {
        for (var visiteJson in visitesData) {
          final visite = Visites(
            id: visiteJson['id'] as int,
            magasinCode: visiteJson['magasin_code'] as int,
            dateVisite: DateTime.parse(visiteJson['date_visite']),
            commentaires: visiteJson['commentaires'] as String?,
            agent: visiteJson['agent'] as int?,
          );
          await visite.saveVisite(visitesBox);
        }
      }
      print('visite OK');

      // Enregistrer les reponses localisation
      if (data['version'] != null) {
        final versionData = data['version'] as List;
        for (var versionJson in versionData) {
          if (versionJson['version'] > lastversion) {
            await produitsBox.clear();
          }
          final version = Version(
              version: versionJson['version'],
              date: DateTime.parse(versionJson['date']));
          await version.saveVersion(versionBox);
        }
        print('version OK');
      }

      // Enregistrer les produits
      final produitsData = data['produits'] as List;
      for (var produitJson in produitsData) {
        final produit = Produits(
          id: produitJson['id'],
          nom: produitJson['nom'],
          code: produitJson['code'],
          tarif1: double.parse(produitJson['tarif1']),
          tarif2: double.parse(produitJson['tarif2']),
          tarif3: double.parse(produitJson['tarif3']),
          tarif4: double.parse(produitJson['tarif4']),
          poid: double.parse(produitJson['poid']),
        );
        await produit.saveProduit(produitsBox);
      }
      print('produit OK');

      // Enregistrer les message
      final messageData = data['message'] as List;
      for (var messageJson in messageData) {
        final message = messageJson['message'];
        final actualmessage = await _prefsHelper.getText('message') ?? '';
        if (actualmessage != message) {
          _prefsHelper.saveText('message', message);
        }
      }
      print('message OK');

      // Enregistrer les agents
      final agentsData = data['agents_commerciaux'] as List;
      for (var agentJson in agentsData) {
        final agent = AgentsCommerciaux(
          id: agentJson['id'] as int,
          nom: agentJson['nom'] as String,
          prenom: agentJson['prenom'] as String,
          contact: agentJson['contact'] as String?,
          motDePasse: agentJson['mot_de_passe'] as String,
        );
        await agent.saveAgent(agentsBox);
      }
      print('agent OK');

      // Enregistrer les activites
      final activitesData = data['historique_activite'] as List;
      for (var activiteJson in activitesData) {
        final activite = HistoriqueActivite(
          id: activiteJson['id'],
          agentId: activiteJson['agent_id'],
          dateActivite: DateTime.parse(activiteJson['date_activite']),
          activite: activiteJson['activite'],
          magasinId: activiteJson['magasin_id'],
          latitude: activiteJson['latitude'],
          longitude: activiteJson['longitude'],
          agentPrenom: activiteJson['agent_prenom'],
        );
        await activite.saveActivite(activitesBox);
      }
      print('historique OK');

      // Enregistrer les activites
      final sondagesData = data['sondages'] as List;
      for (var sondageJson in sondagesData) {
        final sondage = Sondages(
          id: int.parse(sondageJson['id'].toString()),
          dateCreation: DateTime.parse(sondageJson['date_creation']),
          contenuTexte: sondageJson['contenu_texte'],
          typeReponse: sondageJson['type_reponse'].toString(),
        );
        await sondage.saveSondage(sondagesBox);
      }
      print('sondages OK');

      // Enregistrer les reponses text
      final reponsetextsData = data['reponse_texte'] as List;
      for (var reponsetextJson in reponsetextsData) {
        final reponsetext = ReponseTexte(
            id: reponsetextJson['id'],
            sondage: reponsetextJson['sondage'],
            texte: reponsetextJson['texte'],
            agentId: reponsetextJson['agent_id'],
            agentPrenom: reponsetextJson['agent_prenom']);
        await reponsetext.saveReponseText(reponsestextBox);
      }
      print('reponsetxt OK');

      // Enregistrer les reponses image
      final reponsesimageData = data['reponse_image'] as List;
      for (var reponseimageJson in reponsesimageData) {
        final reponseimage = ReponseImage(
          id: reponseimageJson['id'],
          sondage: reponseimageJson['sondage'],
          image: reponseimageJson['image'],
          agentId: reponseimageJson['agent_id'],
          agentPrenom: reponseimageJson['agent_prenom'],
        );
        await reponseimage.saveReponseImage(reponsesimageBox);
      }
      print('reponseimg OK');

      // Enregistrer les reponses localisation
      final reponseslocalisationData = data['reponse_localisation'] as List;
      for (var reponselocalisationJson in reponseslocalisationData) {
        final reponselocalisation = ReponseLocalisation(
          id: reponselocalisationJson['id'],
          sondage: reponselocalisationJson['sondage'],
          latitude: double.parse(reponselocalisationJson['latitude']),
          longitude: double.parse(reponselocalisationJson['longitude']),
          localisation: reponselocalisationJson['localisation'],
          agentId: reponselocalisationJson['agent_id'],
          agentPrenom: reponselocalisationJson['agent_prenom'],
        );
        await reponselocalisation
            .saveReponseLocalisation(reponseslocalisationBox);
      }
      print('reponseloc OK');
    } else {
      print('Erreur API : ${response.statusCode}');
    }
  } catch (e) {
    print('Erreur de collecte périodique : $e');
  }
}

int getLastCommandeProduitId(Box<CommandesProduits> commandesProduitsBox) {
  if (commandesProduitsBox.isEmpty) return 0;
  return commandesProduitsBox.values
      .map((e) => e.id)
      .reduce((a, b) => a > b ? a : b);
}

int getLastMagasinId(Box<Magasin> magasinsBox) {
  if (magasinsBox.isEmpty) return 0;
  return magasinsBox.values.map((e) => e.id).reduce((a, b) => a > b ? a : b);
}

int getLastPaiementId(Box<Paiement> paiementsBox) {
  if (paiementsBox.isEmpty) return 0;
  return paiementsBox.values
      .map((e) => e.idPaiement)
      .reduce((a, b) => a > b ? a : b);
}

int getLastProspectionId(Box<Prospection> prospectionsBox) {
  if (prospectionsBox.isEmpty) return 0;
  return prospectionsBox.values
      .map((e) => e.id)
      .reduce((a, b) => a > b ? a : b);
}

int getLastVeilleId(Box<VeilleConcurrentielle> veillesConcurrentielleBox) {
  if (veillesConcurrentielleBox.isEmpty) return 0;
  return veillesConcurrentielleBox.values
      .map((e) => e.id)
      .reduce((a, b) => a > b ? a : b);
}

int getLastVisiteId(Box<Visites> visitesBox) {
  if (visitesBox.isEmpty) return 0;
  return visitesBox.values.map((e) => e.id).reduce((a, b) => a > b ? a : b);
}

int getLastProduitId(Box<Produits> produitsBox) {
  if (produitsBox.isEmpty) return 0;
  return produitsBox.values.map((e) => e.id).reduce((a, b) => a > b ? a : b);
}

int getLastAgentId(Box<AgentsCommerciaux> agentsBox) {
  if (agentsBox.isEmpty) return 0;
  return agentsBox.values.map((e) => e.id).reduce((a, b) => a > b ? a : b);
}

int getLastActivitesId(Box<HistoriqueActivite> activitesBox) {
  if (activitesBox.isEmpty) return 0;
  return activitesBox.values.map((e) => e.id).reduce((a, b) => a > b ? a : b);
}

int getLastSondagesId(Box<Sondages> sondagesBox) {
  if (sondagesBox.isEmpty) return 0;
  return sondagesBox.values.map((e) => e.id).reduce((a, b) => a > b ? a : b);
}

int getLastReponsesTextId(Box<ReponseTexte> reponsestextBox) {
  if (reponsestextBox.isEmpty) return 0;
  return reponsestextBox.values
      .map((e) => e.id)
      .reduce((a, b) => a > b ? a : b);
}

int getLastReponsesImageId(Box<ReponseImage> reponsesimageBox) {
  if (reponsesimageBox.isEmpty) return 0;
  return reponsesimageBox.values
      .map((e) => e.id)
      .reduce((a, b) => a > b ? a : b);
}

int getLastReponsesLocalisationId(
    Box<ReponseLocalisation> reponseslocalisationBox) {
  if (reponseslocalisationBox.isEmpty) return 0;
  return reponseslocalisationBox.values
      .map((e) => e.id)
      .reduce((a, b) => a > b ? a : b);
}

int getLastVersion(Box<Version> versionBox) {
  if (versionBox.isEmpty) return 0;
  return versionBox.values
      .map((e) => e.version)
      .reduce((a, b) => a > b ? a : b);
}
