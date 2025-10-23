import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:savonnerie_admin/configs/configs.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiService {
    final String _baseUrl = '${Configs.apiBaseUrl}/savonnerie/api/admin_login.php';

  // Instance de FlutterSecureStorage
   final storage = const FlutterSecureStorage();

   Future<Map<String, dynamic>> login({
  required String username,
  required String password,
}) async {
  try {
    final response = await http.post(
      Uri.parse(_baseUrl),
      body: jsonEncode({
        'identifiant': username,
        'password': password,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['message'] == 'success') {
      print("Connexion réussie, sauvegarde des données...");

      try {
        await storage.write(key: 'identifiant', value: username);
        await storage.write(key: 'password', value: password);
        await storage.write(key: 'userId', value: data['id'].toString());
        print('Données sauvegardées avec succès');
      } catch (e) {
        print('Erreur lors de la sauvegarde dans SecureStorage: $e');
        return {'success': false, 'message': 'Erreur interne lors de la sauvegarde'};
      }

      return data; // Retourne les données de la réponse API
    } else {
      return {'success': false, 'message': 'Échec de la connexion: ${data['message']}'};
    }
  } catch (e) {
    print('Erreur: $e');
    return {'success': false, 'message': 'Erreur réseau ou serveur'};
  }
}

}
