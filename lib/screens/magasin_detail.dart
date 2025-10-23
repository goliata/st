import 'dart:io'; // Nécessaire pour détecter les plateformes.
import 'package:flutter/foundation.dart'; // Nécessaire pour `kIsWeb`.
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:savonnerie_admin/database/magasins_model.dart';
import 'package:savonnerie_admin/database/agents_commerciaux_model.dart';
import 'package:savonnerie_admin/configs/configs.dart';
import 'package:savonnerie_admin/screens/magasin_sur_carte.dart';
import 'package:savonnerie_admin/screens/modifier_magasin_page.dart';
import 'package:savonnerie_admin/widget/list_commande_par_magasin_widget.dart';
import 'package:savonnerie_admin/widget/recentactivites_magasin.dart';
import 'package:savonnerie_admin/widget/photo_view.dart';
import 'package:url_launcher/url_launcher.dart';

class MagasinDetailPage extends StatelessWidget {
  final int magasinId;

  const MagasinDetailPage({Key? key, required this.magasinId})
      : super(key: key);

  Future<void> _makePhoneCall(String phoneNumber) async {
    // Vérifiez si la plateforme supporte les appels téléphoniques.
    if (kIsWeb || !(Platform.isAndroid || Platform.isIOS)) {
      // Montrez une alerte pour indiquer que l'action n'est pas supportée.
      return;
    }

    final Uri launchUri = Uri(
      scheme: 'tel',
      path: phoneNumber,
    );

    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    } else {}
  }

  @override
  Widget build(BuildContext context) {
    final magasinsBox = Hive.box<Magasin>('magasinsBox');
    final agentsBox = Hive.box<AgentsCommerciaux>('agentsBox');
    final magasin = magasinsBox.get(magasinId);

    if (magasin == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Magasin introuvable'),
        ),
        body: const Center(
          child: Text('Aucun magasin trouvé pour cet ID.'),
        ),
      );
    }

    final agent = agentsBox.get(magasin.agent);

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
            Text(
              magasin.nom,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => FullScreenImageWidget(
                        imageUrl:
                            '${Configs.apiBaseUrl}/savonnerie/magasin/${magasin.photo}',
                      ),
                    ),
                  );
                },
                child: Image.network(
                  '${Configs.apiBaseUrl}/savonnerie/magasin/${magasin.photo}',
                  height: 200,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                magasin.nom,
                style:
                    const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text('Propriétaire: ${magasin.proprietaire}'),
              Text('Code: ${magasin.code}'),
              Text('Contact: 0${magasin.contact ?? "N/A"}'),
              Text('RP : ${agent?.prenom ?? "N/A"} ${agent?.id ?? ""}'),
              Text('Localisation: ${magasin.localisation ?? "N/A"}'),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              SingleMagasinMapPage(magasin: magasin),
                        ),
                      );
                    },
                    icon: const Icon(Icons.map),
                    label: const Text('Voir sur la carte'),
                    style: ElevatedButton.styleFrom(
                      foregroundColor: Colors.black,
                      backgroundColor: Colors.yellow,
                      minimumSize: const Size(150, 40),
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      _makePhoneCall('0${magasin.contact ?? ""}');
                    },
                    icon: const Icon(Icons.phone),
                    label: const Text('Appeler'),
                    style: ElevatedButton.styleFrom(
                      foregroundColor: Colors.white,
                      backgroundColor: Colors.green,
                      minimumSize: const Size(150, 40),
                    ),
                  ),
                ],
              ),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          ModifierMagasinPage(magasin: magasin),
                    ),
                  );
                },
                icon: const Icon(Icons.edit),
                label: const Text("Modifier"),
                style: ElevatedButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: Colors.blueAccent,
                  minimumSize: const Size(150, 40),
                ),
              ),
              const SizedBox(height: 16),

              const SizedBox(height: 16),
              ActivitesListWidget(
                  magasinCode: magasin.code), // Ajouter la liste des visites
              const SizedBox(height: 16),
              CommandeListWidget(
                  magasinCode: magasin.code), // Ajouter la liste des commandes
            ],
          ),
        ),
      ),
    );
  }
}
