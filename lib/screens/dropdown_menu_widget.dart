import 'package:flutter/material.dart';

class DropdownMenuWidget extends StatelessWidget {
  final String periodeSelectionnee;
  final Function(String) mettreAJourPeriode;

  const DropdownMenuWidget({
    Key? key,
    required this.periodeSelectionnee,
    required this.mettreAJourPeriode,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DropdownButton<String>(
      value: periodeSelectionnee,
      items: <String>[
        'Aujourd\'hui',
        'Cette semaine',
        'Ce mois-ci',
        'Cette année',
        'Toutes les périodes',
        'Date spécifique'
      ].map((String value) {
        return DropdownMenuItem<String>(
          value: value,
          child: Text(value),
        );
      }).toList(),
      onChanged: (valeur) {
        if (valeur != null) {
          mettreAJourPeriode(valeur);
        }
      },
    );
  }
}
