import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:savonnerie_admin/configs/configs.dart';
import 'package:savonnerie_admin/database/reponse_image_model.dart';
import 'package:savonnerie_admin/widget/photo_view.dart'; // Assurez-vous d'importer le FullScreenImageWidget

class ReponsesImageWidget extends StatefulWidget {
  final int sondageId;

  const ReponsesImageWidget({required this.sondageId, Key? key}) : super(key: key);

  @override
  _ReponsesImageWidgetState createState() => _ReponsesImageWidgetState();
}

class _ReponsesImageWidgetState extends State<ReponsesImageWidget> {
  final ScrollController _scrollController = ScrollController();

  void _scrollToPrevious() {
    _scrollController.animateTo(
      _scrollController.position.pixels - 150,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _scrollToNext() {
    _scrollController.animateTo(
      _scrollController.position.pixels + 150,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final box = Hive.box<ReponseImage>('reponsesimageBox');

    if (!box.isOpen) {
      return const Center(
        child: Text('Erreur : La boîte Hive n\'est pas ouverte.'),
      );
    }

    return ValueListenableBuilder(
      valueListenable: box.listenable(),
      builder: (context, Box<ReponseImage> box, _) {
        final filteredResponses = box.values
            .where((response) => response.sondage == widget.sondageId)
            .toList();

        if (filteredResponses.isEmpty) {
          return const Center(
            child: Text('Aucune réponse pour ce sondage.'),
          );
        }

        return Stack(
          alignment: Alignment.center,
          children: [
            ListView.builder(
              controller: _scrollController,
              scrollDirection: Axis.horizontal,
              itemCount: filteredResponses.length,
              itemBuilder: (context, index) {
                final response = filteredResponses[index];
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => FullScreenImageWidget(
                          imageUrl: '${Configs.apiBaseUrl}/savonnerie/sondage/${response.image}',
                        ),
                      ),
                    );
                  },
                  child: Card(
                    margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: CachedNetworkImage(
                            fit: BoxFit.cover,
                            width: 150,
                            height: 150,
                            imageUrl: '${Configs.apiBaseUrl}/savonnerie/sondage/${response.image}',
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(
                            'RP ${response.agentId} - ${response.agentPrenom}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            Positioned(
              left: 0,
              child: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: _scrollToPrevious,
                color: Colors.white.withOpacity(0.7),
              ),
            ),
            Positioned(
              right: 0,
              child: IconButton(
                icon: const Icon(Icons.arrow_forward),
                onPressed: _scrollToNext,
                color: Colors.white.withOpacity(0.7),
              ),
            ),
          ],
        );
      },
    );
  }
}
