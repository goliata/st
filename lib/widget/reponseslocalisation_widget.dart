// ignore_for_file: unused_local_variable

import 'dart:convert';
import 'dart:html' as html;
import 'dart:io'; // Pour le téléchargement sur Android et autres plateformes
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter/foundation.dart';  // Importer foundation.dart pour détecter la plateforme
import 'package:file_picker/file_picker.dart';
import 'package:savonnerie_admin/database/reponse_localisation_model.dart'; // Importer le modèle de reponse_localisation
import 'package:savonnerie_admin/widget/localisation_map.dart'; // Importer le widget de carte

class ReponsesLocalisationWidget extends StatelessWidget {
  final int sondageId;

  const ReponsesLocalisationWidget({required this.sondageId, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final box = Hive.box<ReponseLocalisation>('reponseslocalisationBox');

    if (!box.isOpen) {
      return const Center(
        child: Text('Erreur : La boîte Hive n\'est pas ouverte.'),
      );
    }

    return ValueListenableBuilder(
      valueListenable: box.listenable(),
      builder: (context, Box<ReponseLocalisation> box, _) {
        final filteredResponses = box.values
            .where((response) => response.sondage == sondageId)
            .toList();

        if (filteredResponses.isEmpty) {
          return const Center(
            child: Text('Aucune réponse pour ce sondage.'),
          );
        }

        return Column(
          children: [
            Expanded(
              child: ListView.builder(
                itemCount: filteredResponses.length,
                itemBuilder: (context, index) {
                  final response = filteredResponses[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                    child: ListTile(
                      title: Text('${response.agentPrenom} : ${response.localisation ?? 'Localisation inconnue'}'),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      List<Localisation> localisations = filteredResponses.map((response) {
                        return Localisation(
                          latitude: response.latitude,
                          longitude: response.longitude,
                          agentPrenom: response.agentPrenom,
                          localisation: response.localisation ?? 'Localisation inconnue',
                        );
                      }).toList();

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => LocalisationMapWidget(localisations: localisations),
                        ),
                      );
                    },
                    child: const Text('Voir sur la carte'),
                  ),
                  ElevatedButton(
                    onPressed: () => downloadKML(context, filteredResponses),
                    child: const Text('Télécharger en KML'),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

Future<void> downloadKML(BuildContext context, List<ReponseLocalisation> filteredResponses) async {
  try {
    if (filteredResponses.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Aucune localisation à exporter.'),
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    final kmlFileContent = await generateKMLFile(filteredResponses);
    final fileName = 'localisations_${DateTime.now().toIso8601String().replaceAll(':', '-')}.kml';

    if (kIsWeb) {
      final bytes = utf8.encode(kmlFileContent);
      final blob = html.Blob([bytes], 'application/vnd.google-earth.kml+xml');
      final url = html.Url.createObjectUrlFromBlob(blob);

      final anchor = html.AnchorElement(href: url)
        ..setAttribute("download", fileName)
        ..click();

      html.Url.revokeObjectUrl(url);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Fichier KML téléchargé (Web)'),
          duration: Duration(seconds: 3),
        ),
      );
    } else {
      final selectedPath = await FilePicker.platform.getDirectoryPath();

      if (selectedPath != null) {
        final file = File('$selectedPath/$fileName');
        await file.writeAsString(kmlFileContent);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Fichier KML sauvegardé dans $selectedPath'),
            duration: const Duration(seconds: 3),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Aucun dossier sélectionné.'),
            duration: Duration(seconds: 3),
          ),
        );
      }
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

  static Future<String> generateKMLFile(List<ReponseLocalisation> filteredResponses) async {
  // Fonction d'échappement XML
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

  // Début du fichier KML
  String kmlContent = '''<?xml version="1.0" encoding="UTF-8"?>
<kml xmlns="http://www.opengis.net/kml/2.2">
<Document>
<name>Localisations</name>
<description>Liste des localisations des agents</description>

<!-- Définition du style -->
<Style id="localisationStyle">
  <IconStyle>
    <color>#ff0000ff</color>
    <scale>1.1</scale>
    <Icon>
      <href>http://maps.google.com/mapfiles/kml/paddle/red-circle.png</href>
    </Icon>
  </IconStyle>
  <LabelStyle>
    <scale>1.2</scale>
  </LabelStyle>
</Style>
''';

  for (ReponseLocalisation response in filteredResponses) {
    final prenom = xmlEscape(response.agentPrenom);
    final localisation = xmlEscape(response.localisation ?? "Localisation inconnue");

    kmlContent += '''
  <Placemark>
    <name> RP ${response.agentId} - $prenom : $localisation</name>
    <description>$localisation</description>
    <styleUrl>#localisationStyle</styleUrl>
    <Point>
      <coordinates>${response.longitude},${response.latitude},0</coordinates>
    </Point>
  </Placemark>
''';
  }

  // Fin du fichier KML
  kmlContent += '''
</Document>
</kml>
''';

  return kmlContent;
}

}
