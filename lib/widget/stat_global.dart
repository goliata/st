// Ce widget affiche les statistiques synchronisées : chiffre d'affaire + graphiques
// selon période, agent et produit. Il remplace les anciens widgets séparés.

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:hive/hive.dart';
import 'package:savonnerie_admin/database/commandes_produits_model.dart';
import '../database/commandes_model.dart';
import '../database/agents_commerciaux_model.dart';
import '../database/produits_model.dart';

enum Period { day, week, month, year }

DateTime customDate = DateTime.now(); // utilisé pour la navigation temporelle
const String allAgentsKey = '_ALL_AGENTS_';
const String allProduitsKey = '_ALL_PRODUITS_';

class StatistiquesGlobalesWidget extends StatefulWidget {
  final Box<Commande> commandesBox;
  final Box<AgentsCommerciaux> agentsBox;
  final Box<Produits> produitsBox;

  const StatistiquesGlobalesWidget({
    super.key,
    required this.commandesBox,
    required this.agentsBox,
    required this.produitsBox,
  });

  @override
  State<StatistiquesGlobalesWidget> createState() =>
      _StatistiquesGlobalesWidgetState();
}

class _StatistiquesGlobalesWidgetState
    extends State<StatistiquesGlobalesWidget> {
  Period selectedPeriod = Period.day;
  String selectedAgent = allAgentsKey;
  String selectedProduit = allProduitsKey;

  List<Commande> filteredCommandes = [];

  final NumberFormat numberFormatter = NumberFormat('#,##0.00', 'fr_FR');

  @override
  void initState() {
    super.initState();
    _filterCommandes();
    widget.commandesBox.watch().listen((event) => _filterCommandes());
  }

  void _navigatePeriod(bool forward) {
    setState(() {
      switch (selectedPeriod) {
        case Period.day:
          customDate = customDate.add(Duration(days: forward ? 1 : -1));
          break;
        case Period.week:
          customDate = customDate.add(Duration(days: forward ? 7 : -7));
          break;
        case Period.month:
          customDate = DateTime(
              customDate.year, customDate.month + (forward ? 1 : -1), 1);
          break;
        case Period.year:
          customDate = DateTime(customDate.year + (forward ? 1 : -1));
          break;
      }
      _filterCommandes();
    });
  }

  String _getPeriodLabel() {
    switch (selectedPeriod) {
      case Period.day:
        return DateFormat('EEEE d MMMM yyyy', 'fr_FR').format(customDate);
      case Period.week:
        final start =
            customDate.subtract(Duration(days: customDate.weekday - 1));
        return "Semaine du ${DateFormat('d MMMM yyyy', 'fr_FR').format(start)}";
      case Period.month:
        return DateFormat('MMMM yyyy', 'fr_FR').format(customDate);
      case Period.year:
        return "Année ${customDate.year}";
    }
  }

  void _filterCommandes() {
    DateTime start;
    DateTime end;

    switch (selectedPeriod) {
      case Period.day:
        start = DateTime(customDate.year, customDate.month, customDate.day);
        end = start.add(const Duration(days: 1));
        break;
      case Period.week:
        start = DateTime(customDate.year, customDate.month, customDate.day)
            .subtract(Duration(days: customDate.weekday - 1));
        end = start
            .add(const Duration(days: 6, hours: 23, minutes: 59, seconds: 59));
        break;
      case Period.month:
        start = DateTime(customDate.year, customDate.month, 1);
        end = DateTime(customDate.year, customDate.month + 1, 1)
            .subtract(const Duration(days: 1));
        break;
      case Period.year:
        start = DateTime(customDate.year, 1, 1);
        end = DateTime(customDate.year, 12, 31);
        break;
    }

    filteredCommandes = widget.commandesBox.values.where((commande) {
      final date = DateTime.tryParse(commande.dateCommande);
      if (date == null || date.isBefore(start) || date.isAfter(end))
        return false;

      final matchesAgent = selectedAgent == allAgentsKey ||
          commande.agentPrenom == selectedAgent;
      final matchesProduit = selectedProduit == allProduitsKey ||
          CommandesProduits.findByCommandeId(
            Hive.box<CommandesProduits>('commandesProduitsBox'),
            commande.id,
          ).any((cp) => "${cp.nom} (${cp.produitCode})" == selectedProduit);
      return matchesAgent && matchesProduit;
    }).toList();

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final agents = [
      allAgentsKey,
      ...widget.agentsBox.values.map((e) => e.prenom).toSet()
    ];
    final produits = [
      allProduitsKey,
      ...widget.produitsBox.values.map((e) => "${e.nom} (${e.code})").toSet()
    ];

    double totalMontant =
        filteredCommandes.fold(0, (sum, c) => sum + c.montant);
    double totalPoids =
        filteredCommandes.fold(0, (sum, c) => sum + c.poidTotal);

    final montantColor = totalMontant == 0 ? Colors.red : Colors.green;

    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade700,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              ),
              onPressed: () => _navigatePeriod(false),
              icon: const Icon(Icons.chevron_left),
              label: const Text('Précédent'),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Wrap(
                spacing: 10,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  DropdownButton<Period>(
                    value: selectedPeriod,
                    items: Period.values.map((p) {
                      return DropdownMenuItem(
                        value: p,
                        child: Text({
                          Period.day: 'Par jour',
                          Period.week: 'Par semaine',
                          Period.month: 'Par mois',
                          Period.year: 'Par année',
                        }[p]!),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          selectedPeriod = val;
                          customDate = DateTime.now();
                          _filterCommandes();
                        });
                      }
                    },
                  ),
                  DropdownButton<String>(
                    value: selectedAgent,
                    items: agents.map((a) => DropdownMenuItem(
                          value: a,
                          child: Text(a == allAgentsKey ? 'Tous les agents' : a),
                        )).toList(),
                    onChanged: (val) {
                      selectedAgent = val ?? allAgentsKey;
                      _filterCommandes();
                    },
                  ),
                  DropdownButton<String>(
                    value: selectedProduit,
                    items: produits.map((p) => DropdownMenuItem(
                          value: p,
                          child:
                              Text(p == allProduitsKey ? 'Tous les produits' : p),
                        )).toList(),
                    onChanged: (val) {
                      selectedProduit = val ?? allProduitsKey;
                      _filterCommandes();
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade700,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              ),
              onPressed: () => _navigatePeriod(true),
              icon: const Icon(Icons.chevron_right),
              label: const Text('Suivant'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.payments, color: Colors.green, size: 30),
            const SizedBox(width: 10),
            Text(
              "Chiffre d'affaire (${_getPeriodLabel()}) : ${numberFormatter.format(totalMontant)} Ar",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: montantColor,
                  fontSize: 20,
                )),
          ],
        ),

        const SizedBox(height: 5),
        Text(
            "Poids total vendu: ${numberFormatter.format(totalPoids)} kg",
            style: const TextStyle(fontSize: 16)),
        const SizedBox(height: 20),
        SizedBox(
          height: 500,
          child: Column(
            children: [
              Expanded(
                child: Container(
                  color: Colors.grey.shade100,
                  padding: const EdgeInsets.all(8),
                  child: _buildChart(isMontant: true),
                ),
              ),
              const SizedBox(height: 20),
              const Divider(height: 1),
              Expanded(
                child: Container(
                  color: Colors.grey.shade200,
                  padding: const EdgeInsets.all(8),
                  child: _buildChart(isMontant: false),
                ),
              ),
            ],
          ),
        )
      ],
    );
  }



  Widget _buildChart({required bool isMontant}) {
    double maxY;
    double interval;

    switch (selectedPeriod) {
      case Period.month:
        maxY = isMontant ? 300000000.0 : 30000.0; // 500M / 50T
        interval = isMontant ? 50000000.0 : 5000.0; // 50M / 5T
        break;
      case Period.year:
        maxY = isMontant ? 500000000.0 : 50000.0; // 50 000M / 500T
        interval = isMontant ? 50000000.0 : 10000.0; // 500M / 50T
        break;
      case Period.day:
      case Period.week:
      default:
        maxY = isMontant ? 120000000.0 : 10000.0; // 120M / 20T
        interval = isMontant ? 20000000.0 : 1000.0; // 20M / 2T
        break;
    }

    Map<String, double> data = {};
    if (selectedPeriod == Period.year) {
      for (var i = 1; i <= 12; i++) {
        final key = DateFormat('MMM', 'fr_FR').format(DateTime(0, i));
        data[key] = 0;
      }
      for (var c in filteredCommandes) {
        final date = DateTime.tryParse(c.dateCommande);
        if (date != null) {
          final key = DateFormat('MMM', 'fr_FR').format(date);
          data[key] = (data[key] ?? 0) + (isMontant ? c.montant : c.poidTotal);
        }
      }
    } else if (selectedPeriod == Period.month) {
      for (var i = 1; i <= 5; i++) {
        data['S$i'] = 0;
      }
      for (var c in filteredCommandes) {
        final date = DateTime.tryParse(c.dateCommande);
        if (date != null) {
          final week = ((date.day - 1) ~/ 7) + 1;
          final key = 'S$week';
          data[key] = (data[key] ?? 0) + (isMontant ? c.montant : c.poidTotal);
        }
      }
    } else if (selectedPeriod == Period.day) {
      final label = DateFormat('dd MMM', 'fr_FR').format(customDate);
      data[label] = 0;
      for (var c in filteredCommandes) {
        data[label] =
            (data[label] ?? 0) + (isMontant ? c.montant : c.poidTotal);
      }
    }  else if (selectedPeriod == Period.week) {
  final days = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];
  for (var i = 0; i < 7; i++) {
    data[days[i]] = 0;
  }

  for (var c in filteredCommandes) {
    final date = DateTime.tryParse(c.dateCommande);
    if (date != null) {
      final weekday = date.weekday; // 1 = lundi, 7 = dimanche
      final key = days[weekday - 1];
      data[key] = (data[key] ?? 0) + (isMontant ? c.montant : c.poidTotal);
    }
  }
}

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: BarChart(
        BarChartData(
          maxY: maxY,
          barGroups: data.entries.map((e) {
            return BarChartGroupData(
              x: data.keys.toList().indexOf(e.key),
              barRods: [
                BarChartRodData(
                  toY: e.value,
                  color: isMontant ? Colors.blue : Colors.orange,
                  width: 50,
                  borderRadius: BorderRadius.circular(2),
                ),
              ],
            );
          }).toList(),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: interval,
                reservedSize: 60,
                getTitlesWidget: (value, meta) => Text(
                  isMontant
                      ? '${(value / 1000000).toStringAsFixed(0)} M'
                      : '${(value / 1000).toStringAsFixed(0)} T',
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final idx = value.toInt();
                  if (idx >= 0 && idx < data.keys.length) {
                    return Text(data.keys.elementAt(idx));
                  }
                  return const Text('');
                },
              ),
            ),
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          gridData: FlGridData(show: false),
          borderData: FlBorderData(show: false),
        ),
      ),
    );
  }
}
