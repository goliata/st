import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_map_cancellable_tile_provider/flutter_map_cancellable_tile_provider.dart';

class Localisation {
  final double latitude;
  final double longitude;
  final String agentPrenom;
  final String localisation;

  Localisation({
    required this.latitude,
    required this.longitude,
    required this.agentPrenom,
    required this.localisation,
  });
}

class LocalisationMapWidget extends StatelessWidget {
  final List<Localisation> localisations;

  const LocalisationMapWidget({required this.localisations, Key? key}) : super(key: key);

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
             "Carte des Localisations",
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
      body: FlutterMap(
        options: MapOptions(
          initialCenter: LatLng(-18.8792, 47.5079), // Centre initial de la carte
          initialZoom: 12.0, // Niveau de zoom initial
        ),
        children: [
          TileLayer(
             tileProvider: CancellableNetworkTileProvider(),
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          ),
          MarkerLayer(
            markers: localisations.map((loc) {
              Color markerColor = _getRandomColor(agentColors, loc.agentPrenom);

              return Marker(
                width: 200.0,
                height: 80.0,
                point: LatLng(loc.latitude, loc.longitude),
                child: GestureDetector(
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (BuildContext context) {
                        return AlertDialog(
                          content: Text(
                            '${loc.agentPrenom} - ${loc.localisation}',
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        );
                      },
                    );
                  },
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Icon(Icons.location_on, size: 40, color: markerColor),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              '${loc.agentPrenom} - ${loc.localisation}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                backgroundColor: Colors.black,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
