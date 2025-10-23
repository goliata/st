import 'package:shared_preferences/shared_preferences.dart';

class SharedPreferencesHelper {

  // Sauvegarde d'une donnée (texte) avec une clé
  Future<void> saveText(String key, String value) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);
  }

  // Récupération d'une donnée (texte) en fonction de la clé
  Future<String?> getText(String key) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String? value = prefs.getString(key);
    return value;
  }

  // Mise à jour d'une donnée (texte) en fonction de la clé
  Future<void> updateText(String key, String newValue) async {
    await saveText(key, newValue);  // Utilise la fonction saveText pour la mise à jour
    print('Texte mis à jour : $newValue');
  }

  // Suppression d'une donnée (texte) en fonction de la clé
  Future<void> deleteText(String key) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
    print('Texte supprimé.');
  }

  // Effacer toutes les données
  Future<void> clearAll() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    print('Toutes les données ont été effacées.');
  }
}