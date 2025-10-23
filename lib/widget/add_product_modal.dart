import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:hive/hive.dart';
import 'package:savonnerie_admin/database/produits_model.dart';
import 'package:http/http.dart' as http;
import 'package:savonnerie_admin/configs/configs.dart';

class AddProductModal extends StatefulWidget {
  final Box<Produits> produitsBox;

  const AddProductModal({super.key, required this.produitsBox});

  @override
  State<AddProductModal> createState() => _AddProductModalState();
}

class _AddProductModalState extends State<AddProductModal> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nomController = TextEditingController();
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _poidController = TextEditingController();
  final TextEditingController _tarif1Controller = TextEditingController();
  final TextEditingController _tarif2Controller = TextEditingController();
  final TextEditingController _tarif3Controller = TextEditingController();
  final TextEditingController _tarif4Controller = TextEditingController();

  bool _isSubmitting = false;

  // Fonction pour envoyer les données à l'API
  // Fonction pour envoyer les données à l'API
  Future<bool> _submitProduct() async {
    // Récupérer la liste de tous les IDs existants
    final allKeys = widget.produitsBox.keys.toList();
    int newId;

    if (allKeys.isEmpty) {
      newId = 1;
    } else {
      newId = allKeys.reduce((curr, next) => curr > next ? curr : next) + 1;
    }

    try {
      // Conversion des champs avec virgule en point et validation
      double tarif1 = parseDecimal(_tarif1Controller.text);
      double tarif2 = parseDecimal(_tarif2Controller.text);
      double tarif3 = parseDecimal(_tarif3Controller.text);
      double tarif4 = parseDecimal(_tarif4Controller.text);
      double poid = parseDecimal(_poidController.text);
      int code = parseInt(_codeController.text);

      final produit = Produits(
        id: newId,
        nom: _nomController.text.toString(),
        code: code,
        tarif1: tarif1,
        tarif2: tarif2,
        tarif3: tarif3,
        tarif4: tarif4,
        poid: poid,
      );

      final response = await http.post(
        Uri.parse('${Configs.apiBaseUrl}/savonnerie/api/ajouter_produit.php'),
        body: jsonEncode(produit.toJson()),
      );
      final data = jsonDecode(response.body);
      if (data['success'] == true) {
        final newproduit = Produits(
          id: int.parse(data['id']),
          nom: _nomController.text.toString(),
          code: code,
          tarif1: tarif1,
          tarif2: tarif2,
          tarif3: tarif3,
          tarif4: tarif4,
          poid: poid,
        );
        await newproduit.saveProduit(widget.produitsBox);
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          // Permet le défilement
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Ajouter un produit',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                _buildTextField(_nomController, 'Nom du produit'),
                const SizedBox(height: 8),
                _buildTextField(_codeController, 'Code du produit',
                    keyboardType: TextInputType.number),
                const SizedBox(height: 8),
                _buildTextField(_poidController, 'Poids (kg)',
                    keyboardType: TextInputType.number),
                const SizedBox(height: 8),
                _buildTextField(_tarif1Controller, 'Tarif 1',
                    keyboardType: TextInputType.number),
                const SizedBox(height: 8),
                _buildTextField(_tarif2Controller, 'Tarif 2',
                    keyboardType: TextInputType.number),
                const SizedBox(height: 8),
                _buildTextField(_tarif3Controller, 'Tarif 3',
                    keyboardType: TextInputType.number),
                const SizedBox(height: 8),
                _buildTextField(_tarif4Controller, 'Tarif 4',
                    keyboardType: TextInputType.number),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                      ),
                      child: const Text('Annuler',
                          style: TextStyle(color: Colors.white)),
                    ),
                    ElevatedButton(
                      onPressed: () async {
                        if (_formKey.currentState!.validate()) {
                          final confirmed =
                              await _showConfirmationModal(context);

                          if (confirmed) {
                            setState(() => _isSubmitting = true);
                            final success = await _submitProduct();
                            setState(() => _isSubmitting = false);

                            if (success) {
                              // Ferme le modal principal après succès
                              _showSuccessModal(context);
                            } else {
                              _showErrorModal(context);
                            }
                          } else {
                            // Si la confirmation est refusée, ne fais rien
                          }
                        } else {
                          // Si le formulaire n'est pas valide, ne fais rien
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                      ),
                      child: _isSubmitting
                          ? const SpinKitCircle(color: Colors.white, size: 20)
                          : const Text('Ajouter',
                              style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label,
      {TextInputType keyboardType = TextInputType.text}) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Ce champ est requis';
        }
        return null;
      },
    );
  }

  Future<bool> _showConfirmationModal(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: const Text('Confirmation'),
              content: const Text('Voulez-vous vraiment ajouter ce produit ?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Annuler'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Confirmer'),
                ),
              ],
            );
          },
        ) ??
        false;
  }

  void _showSuccessModal(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false, // Désactive la fermeture en cliquant en dehors
      builder: (context) {
        return AlertDialog(
          title: const Text('Succès'),
          content: const Text('Produit ajouté avec succès.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context); // Ferme le modal de succès
                Navigator.pop(context); // Ferme le modal principal
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  void _showErrorModal(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Erreur'),
          content: const Text('Une erreur est survenue. Veuillez réessayer.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }
}

int parseInt(String input) {
  // Supprime les espaces et vérifie que c'est un nombre entier valide
  input = input.trim();
  if (RegExp(r'^\d+$').hasMatch(input)) {
    return int.parse(input);
  } else {
    throw FormatException('Le code doit être un entier');
  }
}

// Méthode pour convertir une chaîne avec virgule en nombre décimal
double parseDecimal(String input) {
  // Remplace la virgule par un point pour la compatibilité avec l'API
  input = input.replaceAll(',', '.');

  // Vérifie si l'entrée est valide pour un nombre
  if (RegExp(r'^\d+(\.\d+)?$').hasMatch(input)) {
    return double.parse(input);
  } else {
    throw FormatException('Le format du nombre est incorrect');
  }
}
