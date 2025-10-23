// import 'dart:html' as html;
// ignore_for_file: unused_local_variable

import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter/foundation.dart'; // Importer foundation.dart pour détecter la plateforme
import 'package:savonnerie_admin/database/magasins_model.dart';
import 'package:savonnerie_admin/screens/cartes_all_magasins.dart';
import 'package:savonnerie_admin/widget/magasins_list.widget.dart'; // Importer le nouveau widget
import 'dart:html' as html;

class MagasinScreen extends StatelessWidget {
  const MagasinScreen({super.key});

  void navigateTo(BuildContext context, String routeName) {
    Navigator.pushNamed(context, routeName);
  }

  @override
  Widget build(BuildContext context) {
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
              'Magasins',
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
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Bouton avec largeur réduite
            Align(
              alignment: Alignment.center,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const MagasinMapPage()),
                  );
                },
                icon: const Icon(Icons.location_on),
                label: const Text('Afficher tous les magasins sur la carte'),
                style: ElevatedButton.styleFrom(
                  foregroundColor: Colors.black,
                  backgroundColor: Colors.yellow, // Couleur du texte
                ),
              ),
            ),
            const SizedBox(height: 8), // Espace entre les deux boutons
            Align(
              alignment: Alignment.center,
              child: ElevatedButton.icon(
                onPressed: () => downloadKML(context),
                icon: const Icon(Icons.download),
                label: const Text('Télécharger fichier KML'),
                style: ElevatedButton.styleFrom(
                  foregroundColor: Colors.black,
                  backgroundColor: Colors.yellow, // Couleur du texte
                ),
              ),
            ),
            const Expanded(
              child: MagasinListWidget(), // Afficher la liste des magasins
            ),
          ],
        ),
      ),
    );
  }

  Future<void> downloadKML(BuildContext context) async {
    try {
      // Charger la box Hive des magasins
      final box = Hive.box<Magasin>('magasinsBox');

      // Générer le fichier KML
      final kmlFileContent = await generateKMLFile(box);

      if (kIsWeb) {
        final bytes = utf8.encode(kmlFileContent);
        final blob = html.Blob([bytes], 'application/vnd.google-earth.kml+xml');
        final url = html.Url.createObjectUrlFromBlob(blob);

        final anchor = html.AnchorElement(href: url)
          ..setAttribute("download", "magasins.kml")
          ..click();

        html.Url.revokeObjectUrl(url); // libérer l’URL après le click
      } else {
        // Code pour Android ou autres plateformes
        final downloadDirectory = Directory('/storage/emulated/0/Download');

        if (!downloadDirectory.existsSync()) {
          downloadDirectory.createSync(recursive: true);
        }

        final file = File('${downloadDirectory.path}/magasins.kml');
        await file.writeAsString(kmlFileContent);

        // Afficher une confirmation
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Fichier KML téléchargé'),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      print('Erreur : $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur : $e'),
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  static Future<String> generateKMLFile(Box<Magasin> box) async {
    List<Magasin> magasins = box.values.toList();

    String xmlEscape(String input) {
      return input
          .replaceAll('&', '&amp;')
          .replaceAll('<', '&lt;')
          .replaceAll('>', '&gt;')
          .replaceAll('"', '&quot;')
          .replaceAll("'", '&apos;')
          .replaceAll('’', "'")
          .replaceAll('“', '"')
          .replaceAll('”', '"')
          .replaceAll('–', '-')
          .replaceAll('…', '...')
          .replaceAll('\u00a0', ' ');
    }

    String kmlContent = '''<?xml version="1.0" encoding="UTF-8"?>
<kml xmlns="http://www.opengis.net/kml/2.2">
<Document>
<name>Magasins</name>
<description>Liste des magasins</description>

<!-- Style avec Label masqué -->
<Style id="magasinStyle">
  <IconStyle>
    <color>#ff0000ff</color>
    <scale>1.1</scale>
    <Icon>
      <href>http://maps.google.com/mapfiles/kml/paddle/red-circle.png</href>
    </Icon>
  </IconStyle>
  <LabelStyle>
    <scale>0.0</scale>
  </LabelStyle>
</Style>
''';

    for (Magasin magasin in magasins) {
      final nom = xmlEscape(magasin.nom);
      final agent = magasin.agent;
      final agentPrenom = xmlEscape(magasin.agentPrenom);
      final contact = magasin.contact != null
          ? '0${magasin.contact.toString()}'
          : 'Non renseigné';
      final localisation = xmlEscape(magasin.localisation ?? 'Non renseignée');
      final latitude = magasin.latitude;
      final longitude = magasin.longitude;

      // Description HTML bien formatée
      final htmlDescription = '''
<![CDATA[
<b>Nom du magasin :</b> $nom<br/>
<b>Agent dédié :</b> $agentPrenom $agent<br/>
<b>Contact du magasin :</b> $contact<br/>
<b>Localisation :</b> $localisation
]]>
''';

      kmlContent += '''
  <Placemark>
    <name>$nom</name>
    <description>$htmlDescription</description>
    <styleUrl>#magasinStyle</styleUrl>
    <Point>
      <coordinates>$longitude,$latitude,0</coordinates>
    </Point>
  </Placemark>
''';
    }

    kmlContent += '''
</Document>
</kml>
''';

    return kmlContent;
  }
}
