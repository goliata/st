import 'package:flutter/material.dart';
import 'dart:convert'; // Pour encoder les données en JSON
import 'package:http/http.dart' as http;
import 'package:savonnerie_admin/configs/configs.dart';
import 'package:savonnerie_admin/service/sharedpreferencehelper.dart';

class MessagePage extends StatefulWidget {
  const MessagePage({super.key});

  @override
  MessagePageState createState() => MessagePageState();
}

class MessagePageState extends State<MessagePage> {
  final String apiUrl =
      "${Configs.apiBaseUrl}/savonnerie/api/message.php"; // Remplacez par l'URL de votre API

  String message = ""; // Variable pour stocker le message à afficher

  @override
  void initState() {
    super.initState();
    _loadMessage(); // Charger le message au démarrage
  }

  // Charger le message depuis SharedPreferences
  Future<void> _loadMessage() async {
    final actualMessage = await SharedPreferencesHelper().getText('message');
    setState(() {
      message = actualMessage ?? ""; // Mettre à jour l'état avec le message
    });
  }

  // Fonction pour envoyer la requête HTTP
  Future<void> _sendMessageToApi(String action, String content) async {
    final Map<String, dynamic> requestData = {
      'action': action,
      'content': content,
    };
    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        body: json.encode(requestData),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        if (responseData['message'] == 'Message ajouté avec succès.' ||
            responseData['message'] == 'Message mis à jour avec succès.' ||
            responseData['message'] == 'Message supprimé avec succès.') {
          // Si l'API répond positivement, mettre à jour les SharedPreferences
          if (action == "delete") {
            _deleteMessageFromPreferences();
          } else {
            _saveMessages(content);
          }
        } else {
          _showError(responseData['message']);
        }
      } else {
        _showError('Erreur de serveur: ${response.statusCode}');
      }
    } catch (e) {
      _showError('Une erreur est survenue. Veuillez réessayer.');
    }
  }

  // Sauvegarder les messages dans SharedPreferences
  Future<void> _saveMessages(String newMessage) async {
    await SharedPreferencesHelper().saveText('message', newMessage);
    // Mettre à jour immédiatement le message dans l'état
    setState(() {
      message = newMessage;
    });
  }

  // Supprimer le message de SharedPreferences
  Future<void> _deleteMessageFromPreferences() async {
    await SharedPreferencesHelper().deleteText('message');
    setState(() {
      message = ""; // Mettre à jour l'état pour refléter la suppression
    });
  }

  // Mettre à jour un message existant
  void _updateMessage(String newContent) async {
    await _sendMessageToApi("update", newContent);
  }

  // Supprimer un message
  void _deleteMessage() async {
    await _sendMessageToApi("delete", "");
  }

  // Fonction pour afficher le modal d'édition
  void _showEditModal(String currentMessage) {
    TextEditingController controller =
        TextEditingController(text: currentMessage);
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(builder: (context, setState) {
          return AlertDialog(
            title: const Text('Modifier le message'),
            content: TextField(
              controller: controller,
              maxLength: 100,
              decoration: const InputDecoration(
                labelText: 'Message',
                border: OutlineInputBorder(),
              ),
            ),
            actions: [
              // Bouton Annuler
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('Annuler'),
              ),
              // Bouton Valider
              ElevatedButton(
                onPressed: isLoading
                    ? null
                    : () async {
                        setState(() {
                          isLoading = true;
                        });

                        _updateMessage(controller.text);

                        setState(() {
                          isLoading = false;
                        });

                        Navigator.pop(context);
                      },
                child: isLoading
                    ? const CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      )
                    : const Text('Valider'),
              ),
            ],
          );
        });
      },
    );
  }

  // Fonction pour afficher le modal d'édition
  void _showInputModal() {
    TextEditingController controller = TextEditingController();
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(builder: (context, setState) {
          return AlertDialog(
            title: const Text('Créer un message pour les RP'),
            content: TextField(
              controller: controller,
              maxLength: 100,
              decoration: const InputDecoration(
                labelText: 'Message',
                border: OutlineInputBorder(),
              ),
            ),
            actions: [
              // Bouton Annuler
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('Annuler'),
              ),
              // Bouton Valider
              ElevatedButton(
                onPressed: isLoading
                    ? null
                    : () async {
                        setState(() {
                          isLoading = true;
                        });

                        _updateMessage(controller.text);

                        setState(() {
                          isLoading = false;
                        });

                        Navigator.pop(context);
                      },
                child: isLoading
                    ? const CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      )
                    : const Text('Valider'),
              ),
            ],
          );
        });
      },
    );
  }

  // Afficher un message d'erreur
  void _showError(String message) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Erreur'),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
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
              'Message pour les RP',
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
          const Divider(),
          Expanded(
            child: message.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Aucun message enregistré.',
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => _showInputModal(),
                          style: ElevatedButton.styleFrom(
                            foregroundColor: Colors.white,
                            backgroundColor: Colors.blueAccent,
                          ),
                          child: const Text('Ajouter un message'),
                        ),
                      ],
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Card(
                      elevation: 8,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(16),
                        title: Text(
                          message,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () => _showEditModal(message),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _deleteMessage(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
