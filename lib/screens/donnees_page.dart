import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:excel/excel.dart';
import 'dart:html' as html;

// Import de tous tes modèles
import 'package:savonnerie_admin/database/agents_commerciaux_model.dart';
import 'package:savonnerie_admin/database/commandes_model.dart';
import 'package:savonnerie_admin/database/historique_activite_model.dart';
import 'package:savonnerie_admin/database/magasins_model.dart';
import 'package:savonnerie_admin/database/paiements_model.dart';
import 'package:savonnerie_admin/database/produits_model.dart';
import 'package:savonnerie_admin/database/prospection_model.dart';
import 'package:savonnerie_admin/database/reponse_image_model.dart';
import 'package:savonnerie_admin/database/reponse_localisation_model.dart';
import 'package:savonnerie_admin/database/reponse_texte_model.dart';
import 'package:savonnerie_admin/database/sondages_model.dart';
import 'package:savonnerie_admin/database/veille_concurrentielle_model.dart';
import 'package:savonnerie_admin/database/visites_model.dart';

class DonneesPage extends StatefulWidget {
  const DonneesPage({super.key});

  @override
  State<DonneesPage> createState() => _DonneesPageState();
}

class _DonneesPageState extends State<DonneesPage> {
  String filtreType = "produits"; 
  List<Map<String, dynamic>> donnees = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<Box> _openBoxIfNeeded<T>(String boxName, {TypeAdapter? adapter}) async {
    if (!Hive.isBoxOpen(boxName)) {
      if (adapter != null && !Hive.isAdapterRegistered(adapter.typeId)) {
        Hive.registerAdapter(adapter);
      }
      return await Hive.openBox<T>(boxName);
    }
    return Hive.box<T>(boxName);
  }

  Future<List<Map<String, dynamic>>> fetchHiveData() async {
    final Map<String, String> boxes = {
      'produits': 'produitsBox',
      'agents': 'agentsBox',
      'commandes': 'commandesBox',
      'magasins': 'magasinsBox',
      'paiements': 'paiementsBox',
      'visites': 'visitesBox',
      'prospections': 'prospectionsBox',
      'veilles': 'veillesConcurrentielleBox',
      'activites': 'activitesBox',
      'sondages': 'sondagesBox',
      'reponseTexte': 'reponsestextBox',
      'reponseImage': 'reponsesimageBox',
      'reponseLocalisation': 'reponseslocalisationBox',
    };

    final boxName = boxes[filtreType];
    if (boxName == null) return [];

    Box box;

    switch (boxName) {
      case 'produitsBox':
        box = await _openBoxIfNeeded<Produits>(boxName, adapter: ProduitsAdapter());
        break;
      case 'agentsBox':
        box = await _openBoxIfNeeded<AgentsCommerciaux>(boxName, adapter: AgentsCommerciauxAdapter());
        break;
      case 'commandesBox':
        box = await _openBoxIfNeeded<Commande>(boxName, adapter: CommandeAdapter());
        break;
      case 'magasinsBox':
        box = await _openBoxIfNeeded<Magasin>(boxName, adapter: MagasinAdapter());
        break;
      case 'paiementsBox':
        box = await _openBoxIfNeeded<Paiement>(boxName, adapter: PaiementAdapter());
        break;
      case 'visitesBox':
        box = await _openBoxIfNeeded<Visites>(boxName, adapter: VisitesAdapter());
        break;
      case 'prospectionsBox':
        box = await _openBoxIfNeeded<Prospection>(boxName, adapter: ProspectionAdapter());
        break;
      case 'veillesConcurrentielleBox':
        box = await _openBoxIfNeeded<VeilleConcurrentielle>(boxName, adapter: VeilleConcurrentielleAdapter());
        break;
      case 'activitesBox':
        box = await _openBoxIfNeeded<HistoriqueActivite>(boxName, adapter: HistoriqueActiviteAdapter());
        break;
      case 'sondagesBox':
        box = await _openBoxIfNeeded<Sondages>(boxName, adapter: SondagesAdapter());
        break;
      case 'reponsestextBox':
        box = await _openBoxIfNeeded<ReponseTexte>(boxName, adapter: ReponseTexteAdapter());
        break;
      case 'reponsesimageBox':
        box = await _openBoxIfNeeded<ReponseImage>(boxName, adapter: ReponseImageAdapter());
        break;
      case 'reponseslocalisationBox':
        box = await _openBoxIfNeeded<ReponseLocalisation>(boxName, adapter: ReponseLocalisationAdapter());
        break;
      default:
        box = await _openBoxIfNeeded(boxName);
    }

    // Conversion sécurisée en Map<String, dynamic>
    return box.values.map<Map<String, dynamic>>((e) {
      try {
        return (e as dynamic).toJson() as Map<String, dynamic>;
      } catch (_) {
        // Si pas de toJson, créer une Map à partir de tous les champs HiveField
        final map = <String, dynamic>{};
        e.runtimeType.toString(); // juste pour éviter warning unused
        final fields = e?.toString() ?? ''; // fallback simple
        map['value'] = fields;
        return map;
      }
    }).toList();
  }

  Future<void> _loadData() async {
    final data = await fetchHiveData();
    setState(() {
      donnees = List<Map<String, dynamic>>.from(data);
    });
  }

  void exportToExcel() {
    if (donnees.isEmpty) return;

    final Excel excel = Excel.createExcel();
    final Sheet sheet = excel['Données'];

    // Titres
    sheet.appendRow(donnees[0].keys.map((k) => TextCellValue(k.toString())).toList());

    // Données
    for (var ligne in donnees) {
      sheet.appendRow(ligne.values.map((v) => TextCellValue(v.toString())).toList());
    }

    final fileBytes = excel.encode();
    final blob = html.Blob([fileBytes], 'application/vnd.ms-excel');
    final url = html.Url.createObjectUrlFromBlob(blob);
    final anchor = html.AnchorElement(href: url)
      ..setAttribute("download", "donnees.xlsx")
      ..click();
    html.Url.revokeObjectUrl(url);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Données"),
        backgroundColor: Colors.teal,
        actions: [
          IconButton(
            onPressed: exportToExcel,
            icon: const Icon(Icons.download),
            tooltip: "Exporter les données visibles",
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: Colors.teal.shade50,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                const Text("Type de données : "),
                const SizedBox(width: 12),
                DropdownButton<String>(
                  value: filtreType,
                  items: const [
                    DropdownMenuItem(value: "produits", child: Text("Produits")),
                    DropdownMenuItem(value: "agents", child: Text("Agents")),
                    DropdownMenuItem(value: "magasins", child: Text("Magasins")),
                    DropdownMenuItem(value: "commandes", child: Text("Commandes")),
                    DropdownMenuItem(value: "paiements", child: Text("Paiements")),
                    DropdownMenuItem(value: "visites", child: Text("Visites")),
                    DropdownMenuItem(value: "prospections", child: Text("Prospections")),
                    DropdownMenuItem(value: "veilles", child: Text("Veilles Concurrentielles")),
                    DropdownMenuItem(value: "activites", child: Text("Activités")),
                    DropdownMenuItem(value: "sondages", child: Text("Sondages")),
                    DropdownMenuItem(value: "reponseTexte", child: Text("Réponses Texte")),
                    DropdownMenuItem(value: "reponseImage", child: Text("Réponses Image")),
                    DropdownMenuItem(value: "reponseLocalisation", child: Text("Réponses Localisation")),
                  ],
                  onChanged: (val) async {
                    if (val != null) {
                      setState(() {
                        filtreType = val;
                      });
                      await _loadData();
                    }
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: donnees.isEmpty
                ? const Center(child: Text("Aucune donnée"))
                : SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columns: donnees[0].keys.map((k) => DataColumn(label: Text(k.toUpperCase()))).toList(),
                      rows: donnees.map((ligne) {
                        return DataRow(
                          cells: ligne.values.map((v) => DataCell(Text(v.toString()))).toList(),
                        );
                      }).toList(),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
