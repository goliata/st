import 'package:flutter/material.dart';
import 'package:savonnerie_admin/widget/magasin_map_widget.dart';

class MagasinMapPage extends StatelessWidget {
  const MagasinMapPage({super.key});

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
              'Carte des Magasins',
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
            Navigator.pop(context);
          },
        ),
      ),
      body: const MagasinMapWidget(), // Le widget de la carte
    );
  }
}
