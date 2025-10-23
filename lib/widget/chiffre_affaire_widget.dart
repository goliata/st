import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:savonnerie_admin/database/commandes_model.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

enum Period { day, week, month, year }

class ChiffreAffaireWidget extends StatefulWidget {
  final Box<Commande> commandesBox;

  const ChiffreAffaireWidget({Key? key, required this.commandesBox}) : super(key: key);

  @override
  _ChiffreAffaireWidgetState createState() => _ChiffreAffaireWidgetState();
}

class _ChiffreAffaireWidgetState extends State<ChiffreAffaireWidget> {
  double ca = 0.0;
  double totalWeight = 0.0; // Poids total
  bool isLoading = true;
  Period _selectedPeriod = Period.day;

  void calculateChiffreAffaire() {
    final commandesBox = widget.commandesBox;
    final now = DateTime.now();
    DateTime startDate;

    switch (_selectedPeriod) {
      case Period.day:
        startDate = DateTime(now.year, now.month, now.day);
        break;
      case Period.week:
        startDate = now.subtract(Duration(days: now.weekday - 1));
        break;
      case Period.month:
        startDate = DateTime(now.year, now.month, 1);
        break;
      case Period.year:
        startDate = DateTime(now.year, 1, 1);
        break;
    }

    final commandes = commandesBox.values.where((commande) {
      final dateCommande = DateTime.parse(commande.dateCommande);
      final endDate = DateTime(now.year, now.month, now.day + 1);
      return dateCommande.isAfter(startDate.subtract(Duration(milliseconds: 1))) &&
          dateCommande.isBefore(endDate);
    });

    double total = commandes.fold(0, (sum, commande) => sum + commande.montant);
    double weight = commandes.fold(0, (sum, commande) => sum + commande.poidTotal);

    setState(() {
      ca = total;
      totalWeight = weight;
      isLoading = false;
    });
  }

  @override
  void initState() {
    super.initState();
    calculateChiffreAffaire();
    widget.commandesBox.listenable().addListener(calculateChiffreAffaire);
  }

  @override
  void dispose() {
    widget.commandesBox.listenable().removeListener(calculateChiffreAffaire);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final formattedCa = NumberFormat("#,##0.00", "fr_FR").format(ca);
    final caColor = ca == 0 ? Colors.red : Colors.green;
    final formattedWeight = NumberFormat("#,##0.00", "fr_FR").format(totalWeight);

    return Column(
      children: [
        isLoading
            ? const SpinKitFadingCircle(
                color: Colors.green,
                size: 50.0,
              )
            : Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.payments,
                        size: 40,
                        color: Colors.green,
                      ),
                      const Text(
                        'Chiffre d\'affaire : ',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '$formattedCa Ar',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: caColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Poids total vendu : $formattedWeight kg',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Radio<Period>(
              value: Period.day,
              groupValue: _selectedPeriod,
              onChanged: (Period? value) {
                setState(() {
                  _selectedPeriod = value!;
                  isLoading = true;
                  calculateChiffreAffaire();
                });
              },
            ),
            const Text('Jour'),
            Radio<Period>(
              value: Period.week,
              groupValue: _selectedPeriod,
              onChanged: (Period? value) {
                setState(() {
                  _selectedPeriod = value!;
                  isLoading = true;
                  calculateChiffreAffaire();
                });
              },
            ),
            const Text('Semaine'),
            Radio<Period>(
              value: Period.month,
              groupValue: _selectedPeriod,
              onChanged: (Period? value) {
                setState(() {
                  _selectedPeriod = value!;
                  isLoading = true;
                  calculateChiffreAffaire();
                });
              },
            ),
            const Text('Mois'),
            Radio<Period>(
              value: Period.year,
              groupValue: _selectedPeriod,
              onChanged: (Period? value) {
                setState(() {
                  _selectedPeriod = value!;
                  isLoading = true;
                  calculateChiffreAffaire();
                });
              },
            ),
            const Text('Année'),
          ],
        ),
      ],
    );
  }
}
