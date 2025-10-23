import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:savonnerie_admin/configs/configs.dart';
import 'package:savonnerie_admin/database/commandes_model.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_spinkit/flutter_spinkit.dart';

class CommandeCommentaireWidget extends StatefulWidget {
  final int commandeId;

  const CommandeCommentaireWidget({super.key, required this.commandeId});

  @override
  _CommandeCommentaireWidgetState createState() =>
      _CommandeCommentaireWidgetState();
}

class _CommandeCommentaireWidgetState
    extends State<CommandeCommentaireWidget> {
  late Box<Commande> commandesBox;
  late Commande? commande;
  late TextEditingController commentaireController;
  bool isLoading = false; // Ajouter une variable de chargement

  @override
  void initState() {
    super.initState();
    commandesBox = Hive.box<Commande>('commandesBox');
    commande = commandesBox.get(widget.commandeId);
    commentaireController =
        TextEditingController(text: commande?.commentaire ?? '');
    // Écoute les changements sur Hive
    commandesBox.watch().listen((event) {
      if (event.key == widget.commandeId) {
        setState(() {
          commande = commandesBox.get(widget.commandeId);
          commentaireController.text = commande?.commentaire ?? '';
        });
      }
    });
  }

  @override
  void dispose() {
    commentaireController.dispose();
    super.dispose();
  }

  Future<void> _updateCommentaire(String commentaire) async {
    setState(() {
      isLoading = true; // Afficher le loader
    });

    final url = '${Configs.apiBaseUrl}/savonnerie/api/update_commentaire.php';

    final response = await http.post(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'commandeId': widget.commandeId,
        'commentaire': commentaire,
      }),
    );

    if (response.statusCode == 200) {
      final responseData = json.decode(response.body);
      if (responseData['message'] == "Commentaire mis à jour") {
        commande?.commentaire = commentaire;
        commandesBox.put(widget.commandeId, commande!);
        print('Commentaire mis à jour avec succès.');
      } else {
        print('Erreur: ${responseData['message']}');
      }
    } else {
      throw Exception('Erreur lors de la mise à jour du commentaire.');
    }

    setState(() {
      isLoading = false; // Cacher le loader
    });
  }

  Future<void> _deleteCommentaire() async {
    setState(() {
      isLoading = true; // Afficher le loader
    });

    final url = '${Configs.apiBaseUrl}/savonnerie/api/delete_commentaire.php';

    final response = await http.post(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'commandeId': widget.commandeId}),
    );

    if (response.statusCode == 200) {
      final responseData = json.decode(response.body);
      if (responseData['message'] == "Commentaire supprimé") {
        commande?.commentaire = '';
        commandesBox.put(widget.commandeId, commande!);
        print('Commentaire supprimé avec succès.');
      } else {
        print('Erreur: ${responseData['message']}');
      }
    } else {
      throw Exception('Erreur lors de la suppression du commentaire.');
    }

    setState(() {
      isLoading = false; // Cacher le loader
    });
  }

  void _showEditDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Modifier le commentaire'),
          content: TextField(
            controller: commentaireController,
            maxLines: null,
            decoration: const InputDecoration(
              hintText: 'Entrez le nouveau commentaire...',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () async {
                final newCommentaire = commentaireController.text;
                await _updateCommentaire(newCommentaire);
                Navigator.pop(context);
              },
              child: const Text('Sauvegarder'),
            ),
          ],
        );
      },
    );
  }

  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Supprimer le commentaire'),
          content: const Text('Êtes-vous sûr de vouloir supprimer ce commentaire ?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () async {
                await _deleteCommentaire();
                Navigator.pop(context);
              },
              child: const Text('Supprimer'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (commande == null) {
      return const Text('Commande non trouvée');
    }

    final commentaireText = commande!.commentaire.isEmpty ? 'Vide' : commande!.commentaire;
    final commentColor = commande!.commentaire.isEmpty ? Colors.grey : Colors.black;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              'Commentaire: $commentaireText',
              style: TextStyle(color: commentColor, fontStyle: FontStyle.italic),
            ),
          ),
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.blue),
                onPressed: _showEditDialog,
              ),
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: commande!.commentaire.isEmpty ? null : _showDeleteDialog,
              ),
            ],
          ),
          if (isLoading)
            const SpinKitCircle(
              color: Colors.blue,
              size: 40.0,
            ), // Afficher le loader
        ],
      ),
    );
  }
}
