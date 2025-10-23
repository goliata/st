import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:savonnerie_admin/database/produits_model.dart';
import 'package:http/http.dart' as http;
import 'package:savonnerie_admin/configs/configs.dart';

class EditProductModal extends StatefulWidget {
  final Produits produit;
  final Box<Produits> produitsBox;

  const EditProductModal({
    super.key,
    required this.produit,
    required this.produitsBox,
  });

  @override
  State<EditProductModal> createState() => _EditProductModalState();
}

class _EditProductModalState extends State<EditProductModal> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nomController;
  late TextEditingController _codeController;
  late TextEditingController _poidController;
  late TextEditingController _tarif1Controller;
  late TextEditingController _tarif2Controller;
  late TextEditingController _tarif3Controller;
  late TextEditingController _tarif4Controller;

  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    // Pré-remplir les champs avec les données du produit
    _nomController = TextEditingController(text: widget.produit.nom);
    _codeController =
        TextEditingController(text: widget.produit.code.toString());
    _poidController =
        TextEditingController(text: widget.produit.poid.toString());
    _tarif1Controller =
        TextEditingController(text: widget.produit.tarif1.toString());
    _tarif2Controller =
        TextEditingController(text: widget.produit.tarif2.toString());
    _tarif3Controller =
        TextEditingController(text: widget.produit.tarif3.toString());
    _tarif4Controller =
        TextEditingController(text: widget.produit.tarif4.toString());
  }

  @override
  void dispose() {
    _nomController.dispose();
    _codeController.dispose();
    _poidController.dispose();
    _tarif1Controller.dispose();
    _tarif2Controller.dispose();
    _tarif3Controller.dispose();
    _tarif4Controller.dispose();
    super.dispose();
  }

  // Fonction pour envoyer la requête API de modification
  Future<bool> _updateProduct() async {
    try {
      double tarif1 = parseDecimal(_tarif1Controller.text);
      double tarif2 = parseDecimal(_tarif2Controller.text);
      double tarif3 = parseDecimal(_tarif3Controller.text);
      double tarif4 = parseDecimal(_tarif4Controller.text);
      double poid = parseDecimal(_poidController.text);
      int code = parseInt(_codeController.text);

      final updatedProduit = Produits(
        id: widget.produit.id,
        nom: _nomController.text,
        code: code,
        tarif1: tarif1,
        tarif2: tarif2,
        tarif3: tarif3,
        tarif4: tarif4,
        poid: poid,
      );

      final response = await http.post(
        Uri.parse('${Configs.apiBaseUrl}/savonnerie/api/modifier_produit.php'),
        body: jsonEncode(updatedProduit.toJson()),
      );
      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        // Mettre à jour la boîte Hive localement
        await updatedProduit.saveProduit(widget.produitsBox);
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
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Modifier un produit',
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
                            final success = await _updateProduct();
                            setState(() => _isSubmitting = false);

                            if (success) {
                              _showSuccessModal(context);
                            } else {
                              _showErrorModal(context);
                            }
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                      ),
                      child: _isSubmitting
                          ? const CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2)
                          : const Text('Modifier',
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
              content: const Text('Voulez-vous vraiment modifier ce produit ?'),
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
          content: const Text('Produit modifié avec succès.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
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
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }
}

int parseInt(String input) {
  input = input.trim();
  if (RegExp(r'^\d+$').hasMatch(input)) {
    return int.parse(input);
  }
  throw FormatException('Le code doit être un entier.');
}

double parseDecimal(String input) {
  input = input.replaceAll(',', '.');
  if (RegExp(r'^\d+(\.\d+)?$').hasMatch(input)) {
    return double.parse(input);
  }
  throw FormatException('Le format du nombre est incorrect.');
}
