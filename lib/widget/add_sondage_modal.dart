import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:savonnerie_admin/configs/configs.dart';
import 'package:savonnerie_admin/database/sondages_model.dart';

class AddSondageModal extends StatefulWidget {
  const AddSondageModal({super.key});

  @override
  State<AddSondageModal> createState() => _AddSondageModalState();
}

class _AddSondageModalState extends State<AddSondageModal> {
  final TextEditingController _questionController = TextEditingController();
  String _selectedType = "texte"; // Valeur par défaut

  bool _isLoading = false;

  Future<void> _saveSondage() async {
    String apiUrl = "${Configs.apiBaseUrl}/savonnerie/api/ajout_sondage.php";

    // Préparer les données à envoyer
    Map<String, String> body = {
      "contenu_texte": _questionController.text,
      "type_reponse": _selectedType,
    };

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );
      final jsonResponse = jsonDecode(response.body);
      print(jsonResponse.toString());
      if (response.statusCode == 200) {
        if (jsonResponse['status'] == "success") {
          int newSondageId = jsonResponse['id']; // ID retourné par l'API

          // Enregistrer dans Hive
          Box<Sondages> sondageBox =
              Hive.box<Sondages>('sondagesBox'); // Ouvrir la box Hive
          Sondages newSondage = Sondages(
            id: newSondageId,
            dateCreation: DateTime.now(),
            contenuTexte: _questionController.text,
            typeReponse: _selectedType,
          );
          await newSondage.saveSondage(sondageBox);

          // Fermer le modal avec succès
          Navigator.of(context).pop(true);
        } else {
          throw Exception("Erreur lors de l'ajout du sondage.");
        }
      } else {
        throw Exception("Erreur serveur : ${response.statusCode}");
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur : ${e.toString()}")),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Ajouter un sondage"),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButton<String>(
            value: _selectedType,
            onChanged: (value) {
              setState(() {
                _selectedType = value!;
              });
            },
            items: const [
              DropdownMenuItem(value: "texte", child: Text("Texte")),
              DropdownMenuItem(value: "photo", child: Text("Photo")),
              DropdownMenuItem(
                  value: "localisation", child: Text("Localisation")),
            ],
          ),
          TextField(
            controller: _questionController,
            decoration: const InputDecoration(
              labelText: "Question du sondage",
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text("Annuler"),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _saveSondage,
          child: _isLoading
              ? const CircularProgressIndicator()
              : const Text("Enregistrer"),
        ),
      ],
    );
  }
}
