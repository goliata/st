import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:savonnerie_admin/database/agents_commerciaux_model.dart';
import 'modifier_agent_action.dart';
import 'supprimer_agent_action.dart';

class AgentModificationModal extends StatefulWidget {
  final int agentId;
  const AgentModificationModal({Key? key, required this.agentId}) : super(key: key);

  @override
  _AgentModificationModalState createState() => _AgentModificationModalState();
}

class _AgentModificationModalState extends State<AgentModificationModal> {
  bool _isPasswordVisible = false; // Pour afficher/masquer le mot de passe

  @override
  Widget build(BuildContext context) {
    final agentsBox = Hive.box<AgentsCommerciaux>('agentsBox');
    final agent = agentsBox.get(widget.agentId);

    if (agent == null) {
      return Scaffold(
        body: Center(child: Text('Agent non trouvé')),
      );
    }

    final _formKey = GlobalKey<FormState>();
    String nom = agent.nom;
    String prenom = agent.prenom;
    String contact = agent.contact ?? '';
    String motDePasse = agent.motDePasse;

    return Dialog(
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Modifier Agent', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    initialValue: nom,
                    decoration: InputDecoration(labelText: 'Nom'),
                    onChanged: (value) => nom = value,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Nom requis';
                      }
                      return null;
                    },
                  ),
                  TextFormField(
                    initialValue: prenom,
                    decoration: InputDecoration(labelText: 'Prénom'),
                    onChanged: (value) => prenom = value,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Prénom requis';
                      }
                      return null;
                    },
                  ),
                  TextFormField(
                    initialValue: contact,
                    decoration: InputDecoration(labelText: 'Contact'),
                    onChanged: (value) => contact = value,
                  ),
                  TextFormField(
                    initialValue: motDePasse,
                    obscureText: !_isPasswordVisible, // Masquer ou afficher le mot de passe
                    decoration: InputDecoration(
                      labelText: 'Mot de passe',
                      suffixIcon: IconButton(
                        icon: Icon(
                          _isPasswordVisible
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                        onPressed: () {
                          setState(() {
                            _isPasswordVisible = !_isPasswordVisible; // Toggle visibility
                          });
                        },
                      ),
                    ),
                    onChanged: (value) => motDePasse = value,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton(
                  onPressed: () {
                    supprimerAgent(context, agent.id, agentsBox);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white, // Texte en blanc
                  ),
                  child: const Text('Supprimer'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white, // Texte en blanc
                  ),
                  child: const Text('Annuler'),
                ),
                ElevatedButton(
                  onPressed: () {
                    modifierAgent(context, _formKey, agent, agentsBox, nom, prenom, contact, motDePasse);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white, // Texte en blanc
                  ),
                  child: const Text('Modifier'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
