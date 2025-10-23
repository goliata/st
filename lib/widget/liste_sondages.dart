import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:savonnerie_admin/database/sondages_model.dart';
import 'package:savonnerie_admin/widget/reponsestexte_widget.dart';
import 'package:savonnerie_admin/widget/reponsesimage_widget.dart'; // Importez le widget ReponsesImageWidget
import 'package:savonnerie_admin/widget/reponseslocalisation_widget.dart'; // Importez le widget ReponsesLocalisationWidget

class ListeSondages extends StatefulWidget {
  final Box<Sondages> sondageBox;

  const ListeSondages({required this.sondageBox, Key? key}) : super(key: key);

  @override
  _ListeSondagesState createState() => _ListeSondagesState();
}

class _ListeSondagesState extends State<ListeSondages> {
  int currentPage = 0; // Page actuelle
  final int itemsPerPage = 5; // Nombre de sondages par page
  late List<bool> expandedStates; // Gère l'état d'extension

  @override
  void initState() {
    super.initState();
    _initializeExpandedStates();
  }

  void _initializeExpandedStates() {
    // Initialise les états d'expansion pour la pagination
    final sondageCount = widget.sondageBox.values.length;
    expandedStates = List<bool>.filled(sondageCount, false);
  }

  List<Sondages> _getSondagesForCurrentPage() {
    // Obtenez les sondages pour la page actuelle
    final sondages = widget.sondageBox.values.toList();
    final startIndex = currentPage * itemsPerPage;
    final endIndex = startIndex + itemsPerPage;
    return sondages.sublist(
      startIndex,
      endIndex > sondages.length ? sondages.length : endIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: widget.sondageBox.listenable(),
      builder: (context, Box<Sondages> box, _) {
        final sondages = box.values.toList();
        final totalPages = (sondages.length / itemsPerPage).ceil(); // Nombre total de pages

        if (expandedStates.length != sondages.length) {
          _initializeExpandedStates(); // Recalibrer les états si le nombre change
        }

        final sondagesForPage = _getSondagesForCurrentPage();

        return Column(
          children: [
            Flexible(
              child: ListView.builder(
                itemCount: sondagesForPage.length,
                itemBuilder: (context, index) {
                  final sondage = sondagesForPage[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: ExpansionTile(
                      title: ListTile(
                        title: Text(
                          'Sondage du ${sondage.dateCreation.toLocal().toString().split(' ')[0]} \n Type : ${sondage.typeReponse}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          sondage.contenuTexte,
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ),
                      children: [
                        if (sondage.typeReponse == 'texte')
                          SizedBox(
                            height: 200, // Fixez une hauteur pour éviter les contraintes infinies
                            child: ReponsesWidget(sondageId: sondage.id),
                          )
                        else if (sondage.typeReponse == 'photo')
                          SizedBox(
                            height: 200, // Fixez une hauteur pour éviter les contraintes infinies
                            child: ReponsesImageWidget(sondageId: sondage.id),
                          )
                        else if (sondage.typeReponse == 'localisation')
                          SizedBox(
                            height: 200, // Fixez une hauteur pour éviter les contraintes infinies
                            child: ReponsesLocalisationWidget(sondageId: sondage.id),
                          )
                        else
                          ListTile(
                            title: const Text(
                              "Contenu supplémentaire ici.",
                              style: TextStyle(fontSize: 16),
                            ),
                            subtitle: Text(
                              sondage.contenuTexte,
                              style: const TextStyle(color: Colors.black54),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
            // Barre de pagination
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ElevatedButton(
                    onPressed: currentPage > 0
                        ? () {
                            setState(() {
                              currentPage--;
                            });
                          }
                        : null,
                    child: const Text('Précédent'),
                  ),
                  Text(
                    'Page ${currentPage + 1} sur $totalPages (${sondages.length} sondages)',
                    style: const TextStyle(fontSize: 14),
                  ),
                  ElevatedButton(
                    onPressed: currentPage < totalPages - 1
                        ? () {
                            setState(() {
                              currentPage++;
                            });
                          }
                        : null,
                    child: const Text('Suivant'),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
