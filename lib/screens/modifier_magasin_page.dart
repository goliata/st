// ignore_for_file: unnecessary_import

import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:savonnerie_admin/database/magasins_model.dart';

class ModifierMagasinPage extends StatefulWidget {
  final Magasin magasin;

  const ModifierMagasinPage({super.key, required this.magasin});

  @override
  State<ModifierMagasinPage> createState() => _ModifierMagasinPageState();
}

class _ModifierMagasinPageState extends State<ModifierMagasinPage> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController nomController;
  late TextEditingController proprietaireController;
  late TextEditingController contactController;
  late TextEditingController localisationController;

  File? _imageFile;
  Uint8List? _webImage;

  @override
  void initState() {
    super.initState();
    nomController = TextEditingController(text: widget.magasin.nom);
    proprietaireController = TextEditingController(text: widget.magasin.proprietaire);
    contactController = TextEditingController(text: widget.magasin.contact?.toString() ?? '');
    localisationController = TextEditingController(text: widget.magasin.localisation ?? '');
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      if (kIsWeb) {
        final bytes = await pickedFile.readAsBytes();
        setState(() => _webImage = bytes);
      } else {
        setState(() => _imageFile = File(pickedFile.path));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final photoUrl = widget.magasin.photo != null
        ? 'https://tonserveur.com/savonnerie/magasin/${widget.magasin.photo}'
        : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Modifier Magasin'),
        backgroundColor: Colors.blueAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              GestureDetector(
                onTap: _pickImage,
                child: Center(
                  child: _imageFile != null
                      ? Image.file(_imageFile!, height: 200)
                      : _webImage != null
                          ? Image.memory(_webImage!, height: 200)
                          : photoUrl != null
                              ? Image.network(photoUrl, height: 200)
                              : const Icon(Icons.camera_alt, size: 100),
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: nomController,
                decoration: const InputDecoration(labelText: 'Nom du magasin'),
                validator: (value) => value!.isEmpty ? 'Champ requis' : null,
              ),
              TextFormField(
                controller: proprietaireController,
                decoration: const InputDecoration(labelText: 'Propriétaire'),
              ),
              TextFormField(
                controller: contactController,
                decoration: const InputDecoration(labelText: 'Contact'),
                keyboardType: TextInputType.phone,
              ),
              TextFormField(
                controller: localisationController,
                decoration: const InputDecoration(labelText: 'Localisation'),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    // À implémenter plus tard : mise à jour Hive et envoi vers l’API
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Formulaire prêt à être soumis.")),
                    );
                  }
                },
                child: const Text('Sauvegarder les modifications'),
              )
            ],
          ),
        ),
      ),
    );
  }
}
