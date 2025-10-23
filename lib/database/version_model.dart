import 'package:hive/hive.dart';

part 'version_model.g.dart'; // Génération des adaptateurs Hive

@HiveType(typeId: 14) // Utilisez un ID différent de celui de la classe `Commande`
class Version {
  @HiveField(0)
  final int version;
  @HiveField(1)
  late DateTime date;
  @HiveField(2)


  Version({
    required this.version,
    required this.date,
  });

  // Méthode pour sauvegarder dans Hive
  Future<void> saveVersion(Box<Version> box) async {
    await box.put(version, this);

  }
}
