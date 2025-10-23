import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:savonnerie_admin/database/paiements_model.dart';
import 'package:savonnerie_admin/database/prospection_model.dart';
import 'package:savonnerie_admin/database/visites_model.dart';
import 'package:savonnerie_admin/database/commandes_model.dart';
import 'dropdown_menu_widget.dart';
import 'button_widget.dart';

class AgentDetailPage extends StatefulWidget {
  final int agentId;
  final String agentnom;

  const AgentDetailPage(
      {Key? key, required this.agentId, required this.agentnom})
      : super(key: key);

  @override
  _AgentDetailPageState createState() => _AgentDetailPageState();
}

class _AgentDetailPageState extends State<AgentDetailPage> {
  String periodeSelectionnee = 'Aujourd\'hui';
  late DateTime debutPeriode;
  late DateTime finPeriode;

  void _mettreAJourPeriode(String nouvellePeriode) {
    final maintenant = DateTime.now();
    switch (nouvellePeriode) {
      case 'Aujourd\'hui':
        debutPeriode =
            DateTime(maintenant.year, maintenant.month, maintenant.day);
        finPeriode = debutPeriode;
        break;
      case 'Hier':
        debutPeriode = maintenant.subtract(Duration(days: 1));
        finPeriode = debutPeriode;
        break;
      case 'Cette semaine':
        debutPeriode =
            maintenant.subtract(Duration(days: maintenant.weekday - 1));
        finPeriode = debutPeriode.add(const Duration(days: 6));
        break;
      case 'Ce mois-ci':
        debutPeriode = DateTime(maintenant.year, maintenant.month, 1);
        finPeriode = DateTime(maintenant.year, maintenant.month + 1, 0);
        break;
      case 'Cette année':
        debutPeriode = DateTime(maintenant.year, 1, 1);
        finPeriode = DateTime(maintenant.year, 12, 31);
        break;
      case 'Date spécifique':
        debutPeriode = DateTime(maintenant.year, maintenant.month,
            maintenant.day); // Par défaut aujourd'hui
        finPeriode = debutPeriode;
        break;
      default:
        debutPeriode = DateTime(2000);
        finPeriode = DateTime(3000);
        break;
    }
    setState(() {
      periodeSelectionnee = nouvellePeriode;
    });
  }

  Future<List<Prospection>> _getProspectionsParPeriode() async {
    final prospectionsBox = Hive.box<Prospection>('prospectionsBox');
    return prospectionsBox.values
        .where((prospection) =>
            prospection.agentId == widget.agentId &&
            prospection.date.isAfter(debutPeriode.subtract(Duration(days: 1))) &&
            prospection.date.isBefore(finPeriode.add(Duration(days: 1))))
        .toList();
  }

  Future<Map<String, dynamic>> _calculerStatistiques() async {
    final commandesBox = Hive.box<Commande>('commandesBox');
    final commandesAgent = commandesBox.values
        .where((commande) =>
            commande.agent == widget.agentId &&
            _estCommandeDansPeriode(commande.dateCommande))
        .toList();

    int nombreCommandes = commandesAgent.length;
    double montantTotal =
        commandesAgent.fold(0.0, (sum, commande) => sum + commande.montant);
    double tonnageTotal =
        commandesAgent.fold(0.0, (sum, commande) => sum + commande.poidTotal);

    return {
      'nombreCommandes': nombreCommandes,
      'montantTotal': montantTotal,
      'tonnageTotal': tonnageTotal,
    };
  }

  bool _estCommandeDansPeriode(String dateCommande) {
    final dateCommandeTime = DateFormat('yyyy-MM-dd').parse(dateCommande);
    return dateCommandeTime.isAfter(debutPeriode.subtract(Duration(days: 1))) &&
        dateCommandeTime.isBefore(finPeriode.add(Duration(days: 1)));
  }

  // Nouvelle méthode pour calculer le nombre de paiements (recouvrements)
  Future<int> _calculerNombreRecouvrements() async {
    final paiementsBox = Hive.box<Paiement>('paiementsBox');
    final paiements = paiementsBox.values
        .where((paiement) =>
            paiement.agentId == widget.agentId &&
            paiement.datePaiement.isAfter(debutPeriode.subtract(Duration(days: 1))) &&
            paiement.datePaiement.isBefore(finPeriode.add(Duration(days: 1))))
        .toList();
    return paiements.length; // Retourne le nombre de paiements dans la période
  }

  @override
  void initState() {
    super.initState();
    _mettreAJourPeriode(periodeSelectionnee);
  }

  @override
  Widget build(BuildContext context) {
    final visitesBox = Hive.box<Visites>('visitesBox');
    final visites = Visites.getVisitesParPeriode(
      visitesBox,
      widget.agentId,
      debut: debutPeriode,
      fin: finPeriode,
    );

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.yellow,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/logo.png',
              height: 40,
            ),
            const SizedBox(width: 8),
            Text(
              widget.agentnom,
              style: const TextStyle(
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
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DropdownMenuWidget(
              periodeSelectionnee: periodeSelectionnee,
              mettreAJourPeriode: _mettreAJourPeriode,
            ),
            SizedBox(height: 16),
            if (periodeSelectionnee == 'Date spécifique') ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  ElevatedButton(
                    onPressed: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2101),
                      );
                      if (date != null) {
                        setState(() {
                          debutPeriode = date;
                          finPeriode = date;
                        });
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                    ),
                    child: Text(
                      'Choisir une date',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                  SizedBox(width: 16),
                  Text(
                    DateFormat('dd/MM/yyyy').format(debutPeriode),
                    style: TextStyle(fontSize: 16),
                  ),
                ],
              ),
            ],
            Text(
              'Nombre de visites (${periodeSelectionnee.toLowerCase()}): ${visites.length}',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),

            // Affichage du nombre de prospections
            FutureBuilder<List<Prospection>>(
              future: _getProspectionsParPeriode(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return CircularProgressIndicator();
                } else if (snapshot.hasError) {
                  return Text('Erreur : ${snapshot.error}');
                } else {
                  final prospections = snapshot.data!;
                  return Text(
                    'Nombre de prospections (${periodeSelectionnee.toLowerCase()}): ${prospections.length}',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  );
                }
              },
            ),
            SizedBox(height: 8),

            // Affichage du nombre de recouvrements
            FutureBuilder<int>(
              future: _calculerNombreRecouvrements(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return CircularProgressIndicator();
                } else if (snapshot.hasError) {
                  return Text('Erreur : ${snapshot.error}');
                } else {
                  final nombreRecouvrements = snapshot.data!;
                  return Text(
                    'Nombre de recouvrements (${periodeSelectionnee.toLowerCase()}): $nombreRecouvrements',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  );
                }
              },
            ),
            SizedBox(height: 8),

            FutureBuilder<Map<String, dynamic>>(
              future: _calculerStatistiques(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return CircularProgressIndicator();
                } else if (snapshot.hasError) {
                  return Text('Erreur : ${snapshot.error}');
                } else {
                  final stats = snapshot.data!;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Nombre de commandes : ${stats['nombreCommandes']}',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Montant perçu : ${stats['montantTotal'].toStringAsFixed(2)} \$',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Tonnage vendu : ${stats['tonnageTotal'].toStringAsFixed(2)} kg',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  );
                }
              },
            ),
            SizedBox(height: 16),
            ButtonWidget(agentId: widget.agentId),
          ],
        ),
      ),
    );
  }
}





