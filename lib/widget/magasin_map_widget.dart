import 'package:flutter/material.dart';
import 'package:flutter_map_cancellable_tile_provider/flutter_map_cancellable_tile_provider.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:latlong2/latlong.dart';
import 'package:savonnerie_admin/database/magasins_model.dart'; // Pour les coordonnées GPS
import 'dart:math';


final List<Color> colorPalette = [
  Colors.red,
  Colors.orange,
  Colors.deepPurple,
  Colors.brown,
  Colors.pink,
  Colors.teal,
  Colors.indigo,
  Colors.deepOrange,
  Colors.amber[800]!,
  Colors.cyan[700]!,
  Colors.lime[800]!,
  Colors.grey[800]!,
  Colors.black,
  const Color(0xFF7B1FA2), // violet foncé
  const Color(0xFF00695C), // vert pétrole foncé
];

Color _getDistinctColor(Map<String, Color> agentColors, String agent, List<Color> palette) {
  if (!agentColors.containsKey(agent)) {
    final usedColors = agentColors.values.toSet();
    final availableColors = palette.where((color) => !usedColors.contains(color)).toList();

    // Si on dépasse la palette, recommence avec des nuances
    if (availableColors.isNotEmpty) {
      agentColors[agent] = availableColors.first;
    } else {
      agentColors[agent] = palette[Random().nextInt(palette.length)];
    }
  }
  return agentColors[agent]!;
}

class MagasinMapWidget extends StatelessWidget {
  const MagasinMapWidget({super.key});


// Fonction qui compare si la nouvelle couleur est trop similaire aux couleurs existantes
  bool _isColorTooSimilar(Color color, List<Color> existingColors) {
    for (Color existingColor in existingColors) {
      if (_colorDistance(color, existingColor) < 100) {
        // Si la distance est inférieure à un seuil (par exemple 100), elles sont considérées comme similaires
        return true;
      }
    }
    return false;
  }

// Fonction pour calculer la distance entre deux couleurs dans l'espace RVB
  int _colorDistance(Color color1, Color color2) {
    int rDiff = color1.red - color2.red;
    int gDiff = color1.green - color2.green;
    int bDiff = color1.blue - color2.blue;
    // Retourne la distance euclidienne au carré
    return rDiff * rDiff + gDiff * gDiff + bDiff * bDiff;
  }

  @override
  Widget build(BuildContext context) {
    final magasinsBox = Hive.box<Magasin>('magasinsBox');

    return ValueListenableBuilder(
      valueListenable: magasinsBox.listenable(),
      builder: (context, Box<Magasin> box, _) {
        if (box.isEmpty) {
          return const Center(child: Text('Aucun magasin trouvé.'));
        }

        final magasins = box.values.toList();
        final agentColors = <String, Color>{};

        return FlutterMap(
          options: MapOptions(
            initialCenter: LatLng(-18.8792, 47.5079),
            initialZoom: 13.0,
          ),
          children: [
            TileLayer(
              tileProvider: CancellableNetworkTileProvider(),
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            ),
            MarkerLayer(
              markers: magasins.map((magasin) {
Color markerColor = _getDistinctColor(agentColors, magasin.agent.toString(), colorPalette);


                return Marker(
                  width: 200.0,
                  height: 80.0,
                  point: LatLng(magasin.latitude, magasin.longitude),
                  child: GestureDetector(
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (BuildContext context) {
                          return AlertDialog(
                            title: Text('Détails du magasin'),
                            content: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('🧼 Nom : ${magasin.nom}'),
                                Text(
                                    '👤 RP : ${magasin.agentPrenom} ${magasin.agent}'),
                                Text(
                                    '📍 Localisation : ${magasin.localisation ?? "Non renseignée"}'),
                                Text(
                                    '📞 Contact : 0${magasin.contact?.toString().padLeft(9, '0') ?? "Non renseigné"}'),
                              ],
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Fermer'),
                              ),
                            ],
                          );
                        },
                      );
                    },
                    child: Icon(
                      Icons.location_on,
                      size: 35,
                      color: markerColor,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        );
      },
    );
  }
}
