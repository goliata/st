import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:hive/hive.dart';
import 'package:savonnerie_admin/configs/configs.dart';
import 'package:savonnerie_admin/database/sondages_model.dart';

class AjouterSondageButton extends StatelessWidget {
  const AjouterSondageButton({Key? key}) : super(key: key);
  final apiUrl = '${Configs.apiBaseUrl}/savonnerie/api/ajout_sondage.php';

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: () => _openSondageModal(context),
      icon: const Icon(Icons.add, size: 24),
      label: const Text("Ajouter un sondage"),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }

  void _openSondageModal(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AjouterSondageModal(apiUrl: apiUrl);
      },
    );
  }
}

class AjouterSondageModal extends StatefulWidget {
  final String apiUrl;

  const AjouterSondageModal({required this.apiUrl, Key? key}) : super(key: key);

  @override
  State<AjouterSondageModal> createState() => _AjouterSondageModalState();
}

class _AjouterSondageModalState extends State<AjouterSondageModal> {
  String selectedOption = "texte";
  TextEditingController descriptionController = TextEditingController();
  bool isLoading = false;

  // Méthode pour envoyer et traiter la soumission du sondage
  Future<void> _submitSondage() async {
    setState(() {
      isLoading = true;
    });

    try {
      final response = await http.post(
        Uri.parse(widget.apiUrl),
        body: jsonEncode({
          "option": selectedOption,
          "description": descriptionController.text,
        }),
      );

      final responseData = json.decode(response.body);
      print(responseData.toString());

        // Sauvegarder le sondage dans Hive
      if (responseData['success'] == true) {
        final sondageBox = Hive.box<Sondages>('sondagesBox');
        final nouveauSondage = Sondages(
          id: int.parse(responseData['id']),
          dateCreation: DateTime.parse(responseData['date']),
          contenuTexte: responseData['texte'],
          typeReponse: selectedOption,
        );
        await sondageBox.put(nouveauSondage.id, nouveauSondage);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Sondage ajouté avec succès!")),
        );
        Navigator.of(context).pop(); // Fermer le modal après succès
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erreur: ${responseData['message']}")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Erreur réseau, veuillez réessayer.")),
      );
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  // Méthode pour ajouter un sondage dans la base Hive

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(
        "Ajouter un sondage",
        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RadioListTile(
            title: const Text("Texte"),
            value: "texte",
            groupValue: selectedOption,
            onChanged: (value) {
              setState(() {
                selectedOption = value.toString();
              });
            },
            activeColor: Colors.teal,
          ),
          RadioListTile(
            title: const Text("Photo"),
            value: "photo",
            groupValue: selectedOption,
            onChanged: (value) {
              setState(() {
                selectedOption = value.toString();
              });
            },
            activeColor: Colors.teal,
          ),
          RadioListTile(
            title: const Text("Localisation"),
            value: "localisation",
            groupValue: selectedOption,
            onChanged: (value) {
              setState(() {
                selectedOption = value.toString();
              });
            },
            activeColor: Colors.teal,
          ),
          const SizedBox(height: 10),
          TextField(
            controller: descriptionController,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: "Description",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              filled: true,
              fillColor: Colors.grey[200],
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text("Annuler"),
          style: TextButton.styleFrom(
            foregroundColor: Colors.red,
          ),
        ),
        ElevatedButton(
          onPressed: isLoading ? null : _submitSondage,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.teal,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            textStyle:
                const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          child: isLoading
              ? const SpinKitFadingCircle(
                  color: Colors.white,
                  size: 20.0,
                )
              : const Text("Valider"),
        ),
      ],
    );
  }
}
