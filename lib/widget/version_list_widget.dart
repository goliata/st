import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:savonnerie_admin/database/produits_model.dart';
import 'package:savonnerie_admin/database/version_model.dart';
import 'package:savonnerie_admin/widget/add_product_modal.dart';

class VersionWidget extends StatefulWidget {
  final Box<Version> versionBox;
  final Box<Produits> produitBox;

  const VersionWidget({super.key, required this.versionBox, required this.produitBox});

  @override
  State<VersionWidget> createState() => _VersionWidgetState();
}

class _VersionWidgetState extends State<VersionWidget> {
  Version? currentVersion;
  late final Box<Version> versionBox;

  @override
  void initState() {
    super.initState();
    versionBox = widget.versionBox;
    _loadVersion();
    // Ajouter un écouteur pour la boîte versionBox
    versionBox.listenable().addListener(_onVersionChanged);
  }

  @override
  void dispose() {
    // Retirer l'écouteur pour éviter les fuites de mémoire
    versionBox.listenable().removeListener(_onVersionChanged);
    super.dispose();
  }

  Future<void> _loadVersion() async {
    // Récupération de la version la plus récente (si disponible)
    if (versionBox.isNotEmpty) {
      setState(() {
        currentVersion = versionBox.values.last;
      });
    }
  }

  void _onVersionChanged() {
    // Appelé lorsque des modifications sont détectées dans versionBox
    _loadVersion();
  }

  @override
  Widget build(BuildContext context) {
    final versionText = currentVersion != null
        ? 'Version ${currentVersion!.version} - MAJ : ${DateFormat('dd/MM/yyyy HH:mm').format(currentVersion!.date)}'
        : 'Aucune version disponible';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Texte de la version et date de dernière modification
          Expanded(
            child: Text(
              versionText,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 12),
          // Bouton "Ajouter"
          ElevatedButton.icon(
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) =>
                    AddProductModal(produitsBox: widget.produitBox),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.0),
              ),
            ),
            icon: const Icon(Icons.add, color: Colors.white),
            label: const Text('Ajouter', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
