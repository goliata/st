// ignore_for_file: unused_local_variable

import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:html' as html;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
// Removed: import 'package:flutter_map_cancellable_tile_provider/flutter_map_cancellable_tile_provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:intl/intl.dart';
import 'package:savonnerie_admin/database/historique_activite_model.dart';
import 'package:savonnerie_admin/database/magasins_model.dart';

class HistoriqueDeplacementPage extends StatefulWidget {
  final int agentId;

  const HistoriqueDeplacementPage({Key? key, required this.agentId})
      : super(key: key);

  @override
  _HistoriqueDeplacementPageState createState() =>
      _HistoriqueDeplacementPageState();
}

class _HistoriqueDeplacementPageState extends State<HistoriqueDeplacementPage> {
  DateTime? _selectedDate;
  List<HistoriqueActivite> filteredActivities = [];
  List<Magasin> _magasins = [];

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
    _loadActivities();
    _loadMagasins();
  }

  void _loadActivities() {
  final box = Hive.box<HistoriqueActivite>('activitesBox');
  setState(() {
    filteredActivities = HistoriqueActivite.findByAgentId(box, widget.agentId)
        .where((activity) =>
            activity.dateActivite.year == _selectedDate!.year &&
            activity.dateActivite.month == _selectedDate!.month &&
            activity.dateActivite.day == _selectedDate!.day)
        .toList()
      ..sort((a, b) =>
          a.dateActivite.compareTo(b.dateActivite)); // Trier par heure
  });

  // Debug: Imprimez les activités filtrées
  print('Activités filtrées: ${filteredActivities.length}');
}

  Color _getRandomColor(Map<String, Color> agentColors, String agent) {
    if (!agentColors.containsKey(agent)) {
      final random = Random();
      Color newColor;

      // Générer une couleur aléatoire jusqu'à ce qu'elle soit suffisamment différente des couleurs existantes
      do {
        newColor = Color.fromARGB(
          255,
          random.nextInt(256),
          random.nextInt(256),
          random.nextInt(256),
        );
      } while (_isColorTooSimilar(newColor, agentColors.values.toList()));

      agentColors[agent] = newColor;
    }
    return agentColors[agent]!;
  }

  bool _isColorTooSimilar(Color color, List<Color> existingColors) {
    for (Color existingColor in existingColors) {
      if (_colorDistance(color, existingColor) < 100) {
        return true;
      }
    }
    return false;
  }

  int _colorDistance(Color color1, Color color2) {
    int rDiff = color1.red - color2.red;
    int gDiff = color1.green - color2.green;
    int bDiff = color1.blue - color2.blue;
    return rDiff * rDiff + gDiff * gDiff + bDiff * bDiff;
  }

  void _loadMagasins() {
    final box = Hive.box<Magasin>('magasinsBox');
    setState(() {
      _magasins = Magasin.getAll(box);
    });
  }

 // Fonction pour générer le fichier KML
Future<void> downloadKML(BuildContext context) async {
  try {
    // Appliquez le filtre sur les activités en fonction de la date sélectionnée
    _loadActivities();

    if (filteredActivities.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Aucune activité trouvée pour cette date'),
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    final kmlContent = await generateKMLFile(filteredActivities);
    final fileName = 'historique_RP_${widget.agentId}_${_selectedDate.toString().replaceAll(':', '-').replaceAll(' ', '_')}.kml';

    if (kIsWeb) {
      final bytes = utf8.encode(kmlContent);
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
      final downloadDirectory = Directory('/storage/emulated/0/Download');

      if (!downloadDirectory.existsSync()) {
        downloadDirectory.createSync(recursive: true);
      }

      final file = File('${downloadDirectory.path}/$fileName');
      await file.writeAsString(kmlContent);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Fichier KML téléchargé'),
          duration: Duration(seconds: 3),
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

// Fonction pour générer le contenu du fichier KML
static Future<String> generateKMLFile(List<HistoriqueActivite> filteredActivities) async {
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
<name>Historique de Déplacement</name>
<description>Liste des déplacements de l'agent</description>

<Style id="deplacementStyle">
  <IconStyle>
    <color>#ff0000ff</color>
    <scale>1.1</scale>
    <Icon>
      <href>http://maps.google.com/mapfiles/kml/paddle/red-circle.png</href>
    </Icon>
  </IconStyle>
</Style>
''';

  for (HistoriqueActivite activity in filteredActivities) {
    final prenom = xmlEscape(activity.agentPrenom);
    final activite = xmlEscape(activity.activite);
    final dateStr = DateFormat.yMd().format(activity.dateActivite);
    final lat = activity.latitude;
    final long = activity.longitude;

    kmlContent += '''
  <Placemark>
    <name>Activité: $prenom - $activite</name>
    <description>$activite le $dateStr</description>
    <styleUrl>#deplacementStyle</styleUrl>
    <Point>
      <coordinates>$long,$lat,0</coordinates>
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
  @override
  Widget build(BuildContext context) {
    final agentColors = <String, Color>{};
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
              'Historique',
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
      body: Column(
        children: [
          ListTile(
            title: const Text('Date'),
            trailing: Text(
              DateFormat.yMd().format(_selectedDate!),
              style: const TextStyle(fontSize: 16),
            ),
            onTap: () async {
              DateTime? picked = await showDatePicker(
                context: context,
                initialDate: _selectedDate!,
                firstDate: DateTime(2000),
                lastDate: DateTime.now(),
              );
              if (picked != null && picked != _selectedDate) {
                setState(() {
                  _selectedDate = picked;
                });
                _loadActivities();
              }
            },
          ),
          Expanded(
            child: FlutterMap(
              options: MapOptions(
                initialCenter: LatLng(-18.8792, 47.5079), // Centrez la carte
                initialZoom: 13.0,
              ),
              children: [
                TileLayer(
                  tileProvider: NetworkTileProvider(),
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                ),
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: filteredActivities
                          .where((activity) =>
                              activity.latitude != null &&
                              activity.longitude != null)
                          .map((activity) =>
                              LatLng(activity.latitude!, activity.longitude!))
                          .toList(),
                      color: Colors.blue,
                      strokeWidth: 4.0,
                    )
                  ],
                ),
                MarkerLayer(
                  markers: [
                    // Marqueurs pour les activités
                    ...filteredActivities
                        .where((activity) =>
                            activity.latitude != null &&
                            activity.longitude != null)
                        .map((activity) => Marker(
                              width: 80.0,
                              height: 80.0,
                              point: LatLng(
                                  activity.latitude!, activity.longitude!),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.location_on,
                                      color: Colors.red, size: 40),
                                  Text(
                                    '${activity.activite}\n${DateFormat.Hm().format(activity.dateActivite)}',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Colors.black,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      backgroundColor: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ))
                        .toList(),
                    // Marqueurs pour les magasins
                    ..._magasins.map((magasin) => Marker(
                          width: 80.0,
                          height: 80.0,
                          point: LatLng(magasin.latitude, magasin.longitude),
                          child: Column(
                            children: [
                              Icon(Icons.store,
                                  color: _getRandomColor(
                                      agentColors, magasin.agentPrenom)),
                              Container(
                                color: Colors.white,
                                child: Text(
                                  '${magasin.nom} \n RP : ${magasin.agentPrenom} ',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => downloadKML(
            context), // Appel de la fonction pour télécharger le KML
        child: const Icon(Icons.download),
        backgroundColor: Colors.blue,
      ),
    );
  }
}
