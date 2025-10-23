import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:savonnerie_admin/database/commandes_model.dart';

class CommandeStatisticsWidget extends StatefulWidget {
  final Box<Commande> commandesBox;

  const CommandeStatisticsWidget({super.key, required this.commandesBox});

  @override
  State<CommandeStatisticsWidget> createState() =>
      _CommandeStatisticsWidgetState();
}

class _CommandeStatisticsWidgetState extends State<CommandeStatisticsWidget> {
  int _weekOffset = 0;
  Map<String, double> _weeklyStatistics = {};

  @override
  void initState() {
    super.initState();
    _loadWeeklyStatistics();

    // Écoute des modifications dans la boîte
    widget.commandesBox.watch().listen((event) {
      _loadWeeklyStatistics();
    });
  }

  Future<void> _loadWeeklyStatistics() async {
    final commandesBox = widget.commandesBox;

    final now = DateTime.now();
    final startOfWeek = now
        .subtract(Duration(days: now.weekday - 1))
        .add(Duration(days: _weekOffset * 7));
    final endOfWeek = startOfWeek.add(const Duration(days: 6));
    final commandes = commandesBox.values.where((commande) {
      final date = DateTime.tryParse(commande.dateCommande);
      return date != null &&
          date.isAfter(startOfWeek.subtract(const Duration(days: 1))) &&
          date.isBefore(endOfWeek.add(const Duration(days: 1)));
    }).toList();

    Map<String, double> stats = {
      for (int i = 0; i < 7; i++)
        _translateDayToFrench(
            DateFormat('EEEE').format(startOfWeek.add(Duration(days: i)))): 0,
    };

    for (var commande in commandes) {
      final date = DateTime.tryParse(commande.dateCommande);
      if (date == null) continue;
      final day = _translateDayToFrench(DateFormat('EEEE').format(date));
      stats[day] = (stats[day] ?? 0) + commande.montant;
    }

    setState(() {
      _weeklyStatistics = stats;
    });
  }

  @override
  Widget build(BuildContext context) {
    const maxY = 120000000.0;

    return Container(
      height: 300,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  setState(() {
                    _weekOffset--;
                    _loadWeeklyStatistics();
                  });
                },
              ),
              Text(
                'Semaine du ${DateFormat('dd/MM').format(DateTime.now().subtract(Duration(days: DateTime.now().weekday - 1)).add(Duration(days: _weekOffset * 7)))}',
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: const Icon(Icons.arrow_forward),
                onPressed: () {
                  setState(() {
                    _weekOffset++;
                    _loadWeeklyStatistics();
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: BarChart(
                BarChartData(
                  barGroups: _weeklyStatistics.entries.map((entry) {
                    final day = entry.key;
                    final montant = entry.value;
                    final color = _getColor(montant > maxY ? maxY : montant);
                    return BarChartGroupData(
                      x: _weeklyStatistics.keys.toList().indexOf(day),
                      barRods: [
                        BarChartRodData(
                          toY: montant > maxY ? maxY : montant,
                          color: color,
                          width: 15,
                        ),
                      ],
                    );
                  }).toList(),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 60,
                        interval: 1000000,
                        getTitlesWidget: (value, meta) {
                        if (value % 10000000 == 0) {
                          // Affiche uniquement pour les multiples de 10 millions
                          return Text('${value ~/ 1000000} M Ar',
                              textAlign: TextAlign.right);
                        }
                        return const SizedBox(); // Pas de texte pour les autres valeurs
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        getTitlesWidget: (value, meta) {
                          final dayIndex = value.toInt();
                          final dayKey =
                              _weeklyStatistics.keys.elementAt(dayIndex);
                          final dayName = dayKey;
                          final date = DateTime.now()
                              .subtract(
                                  Duration(days: DateTime.now().weekday - 1))
                              .add(Duration(days: _weekOffset * 7 + dayIndex));
                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                dayName,
                                style: const TextStyle(fontSize: 12),
                              ),
                              Text(
                                DateFormat('dd/MM').format(date),
                                style: const TextStyle(
                                    fontSize: 10, color: Colors.grey),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    topTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  maxY: maxY,
                  borderData: FlBorderData(show: false),
                  gridData: FlGridData(show: false),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
Color _getColor(double value) {
  const maxY = 120000000.0; // Maximum de 120 millions
  double ratio = value / maxY;
  return Color.lerp(Colors.red, Colors.green, ratio)!;
}

  String _translateDayToFrench(String day) {
    switch (day) {
      case 'Monday':
        return 'Lun';
      case 'Tuesday':
        return 'Mar';
      case 'Wednesday':
        return 'Mer';
      case 'Thursday':
        return 'Jeu';
      case 'Friday':
        return 'Ven';
      case 'Saturday':
        return 'Sam';
      case 'Sunday':
        return 'Dim';
      default:
        return day;
    }
  }
}
