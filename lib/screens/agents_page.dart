import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:savonnerie_admin/database/agents_commerciaux_model.dart';
import 'package:savonnerie_admin/screens/agent_detail_page.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:savonnerie_admin/configs/configs.dart';
import 'package:savonnerie_admin/widget/AgentModificationModal.dart';

class AgentsListPage extends StatefulWidget {
  @override
  _AgentsListPageState createState() => _AgentsListPageState();
}

class _AgentsListPageState extends State<AgentsListPage> {
  String _searchTerm = '';

  Future<void> _showAddAgentDialog(BuildContext context) async {
    final _formKey = GlobalKey<FormState>();
    String nom = '';
    String prenom = '';
    String contact = '';
    String motDePasse = '';

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Ajouter un nouvel agent'),
          content: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  decoration: InputDecoration(labelText: 'Nom'),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Veuillez entrer un nom';
                    }
                    return null;
                  },
                  onChanged: (value) {
                    nom = value;
                  },
                ),
                TextFormField(
                  decoration: InputDecoration(labelText: 'Prénom'),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Veuillez entrer un prénom';
                    }
                    return null;
                  },
                  onChanged: (value) {
                    prenom = value;
                  },
                ),
                TextFormField(
                  decoration: InputDecoration(labelText: 'Contact'),
                  onChanged: (value) {
                    contact = value;
                  },
                ),
                TextFormField(
                  decoration: InputDecoration(labelText: 'Mot de passe'),
                  obscureText: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Veuillez entrer un mot de passe';
                    }
                    return null;
                  },
                  onChanged: (value) {
                    motDePasse = value;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (_formKey.currentState!.validate()) {
                  final response = await http.post(
                    Uri.parse(
                        '${Configs.apiBaseUrl}/savonnerie/api/creer_agent.php'),
                    body: jsonEncode({
                      'nom': nom,
                      'prenom': prenom,
                      'contact': contact,
                      'motDePasse': motDePasse,
                    }),
                  );

                  if (response.statusCode == 200) {
                    final data = jsonDecode(response.body);

                    final newAgent = AgentsCommerciaux(
                      id: int.parse(data['id']),
                      nom: nom,
                      prenom: prenom,
                      contact: contact,
                      motDePasse: motDePasse,
                    );

                    final agentsBox = Hive.box<AgentsCommerciaux>('agentsBox');
                    await newAgent.saveAgent(agentsBox);

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Agent ajouté avec succès')),
                    );

                    setState(() {});

                    Navigator.of(context).pop();
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Échec de l\'ajout de l\'agent')),
                    );
                  }
                }
              },
              child: const Text('Ajouter'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final agentsBox = Hive.box<AgentsCommerciaux>('agentsBox');

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.yellow,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/logo.png',
              height: 40,
            ),
            const SizedBox(width: 8),
            const Text(
              'Liste des Agents',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushReplacementNamed(context, '/home');
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              decoration: InputDecoration(
                labelText: 'Rechercher un agent',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  _searchTerm = value.toLowerCase();
                });
              },
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ValueListenableBuilder(
                valueListenable: agentsBox.listenable(),
                builder: (context, Box<AgentsCommerciaux> box, _) {
                  final agents = box.values
                      .where((agent) =>
                          agent.nom.toLowerCase().contains(_searchTerm) ||
                          agent.prenom.toLowerCase().contains(_searchTerm))
                      .toList();

                  if (agents.isEmpty) {
                    return const Center(child: Text('Aucun agent trouvé.'));
                  }

                  return ListView.builder(
                    itemCount: agents.length,
                    itemBuilder: (context, index) {
                      final agent = agents[index];
                      return Card(
                        child: ListTile(
                          leading:
                              Icon(Icons.person, size: 40, color: Colors.grey),
                          title: Text('RP ${agent.id} - ${agent.nom} ${agent.prenom}'),
                          subtitle: Text('Contact: ${agent.contact ?? "N/A"}'),
                          trailing: IconButton(
                            icon: Icon(Icons.edit, color: Colors.blue),
                            onPressed: () {
                              // Ouvrir le modal de modification pour cet agent
                              showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  return AgentModificationModal(
                                      agentId: agent.id);
                                },
                              );
                            },
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => AgentDetailPage(
                                    agentId: agent.id,
                                    agentnom: '${agent.nom} ${agent.prenom}'),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showAddAgentDialog(context);
        },
        child: const Icon(Icons.person_add),
        backgroundColor: Colors.green,
      ),
    );
  }
}
