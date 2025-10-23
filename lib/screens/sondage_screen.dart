import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:savonnerie_admin/database/sondages_model.dart';
import 'package:savonnerie_admin/widget/ajout_sondage_bouton.dart';
import 'package:savonnerie_admin/widget/liste_sondages.dart';

class SondagePage extends StatefulWidget {
  const SondagePage({super.key});

  @override
  SondagePageState createState() => SondagePageState();
}

class SondagePageState extends State<SondagePage> {
  late Box<Sondages> sondageBox;

  @override
  void initState() {
    super.initState();
    // Ouvrir la base de données Hive
    _openSondageBox();
  }

  Future<void> _openSondageBox() async {
    sondageBox = Hive.box<Sondages>('sondagesBox');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.yellow,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset('assets/logo.png', height: 40),
            const SizedBox(width: 8),
            const Text(
              'Sondage pour les RP',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pushNamed(context, '/home'),
        ),
      ),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: AjouterSondageButton(),
          ),
          Expanded(
            child: sondageBox.isOpen
                ? ListeSondages(sondageBox: sondageBox)
                : const Center(child: CircularProgressIndicator()),
          ),
        ],
      ),
    );
  }
}
