import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:savonnerie_admin/database/data_collector.dart';
import 'package:savonnerie_admin/service/login_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _isPasswordVisible = false; // Variable pour contrôler la visibilité du mot de passe

  Future<void> _login() async {
    restartPeriodicDataCollection();

    setState(() {
      _isLoading = true;
    });

    final response = await ApiService().login(
      username: _usernameController.text.trim(),
      password: _passwordController.text.trim(),
    );

    setState(() {
      _isLoading = false;
    });

    if (response['message'] == "success") {
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      // Afficher le modal en cas d'échec
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text('Erreur'),
            content: Text(response['message'] ?? 'Une erreur s\'est produite.'),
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
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/background.png',
              fit: BoxFit.cover,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                    vertical: 32.0, horizontal: 16.0),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5), // Fond noir transparent
                  borderRadius: BorderRadius.circular(16.0), // Coins arrondis
                ),
                child: Column(
                  mainAxisSize:
                      MainAxisSize.min, // Ajuste la taille à son contenu
                  children: [
                    Image.asset(
                      'assets/logo.png',
                      height: 100.0,
                    ),
                    const SizedBox(height: 32.0),
                    const Text(
                      'CONNEXION ADMIN',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white, // Texte blanc pour le titre
                      ),
                    ),
                    const SizedBox(height: 32.0),
                    SizedBox(
                      width: 300.0, // Réduction de la largeur des champs
                      child: TextField(
                        controller: _usernameController,
                        style: const TextStyle(
                            color: Colors.white), // Texte en blanc
                        decoration: const InputDecoration(
                          labelText: 'Identifiant',
                          labelStyle: TextStyle(
                            color: Colors.white, // Couleur du label en blanc
                            fontWeight: FontWeight.bold, // Gras pour le label
                          ),
                          border: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.white),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.white),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.yellow),
                          ),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 16.0),
                    SizedBox(
                      width: 300.0, // Réduction de la largeur des champs
                      child: TextField(
                        controller: _passwordController,
                        obscureText: !_isPasswordVisible, // Masque ou affiche le mot de passe
                        style: const TextStyle(
                            color: Colors.white), // Texte en blanc
                        decoration: InputDecoration(
                          labelText: 'Mot de passe',
                          labelStyle: const TextStyle(
                            color: Colors.white, // Couleur du label en blanc
                            fontWeight: FontWeight.bold, // Gras pour le label
                          ),
                          border: const OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.white),
                          ),
                          enabledBorder: const OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.white),
                          ),
                          focusedBorder: const OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.yellow),
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _isPasswordVisible
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                              color: Colors.white, // Icône en blanc
                            ),
                            onPressed: () {
                              setState(() {
                                _isPasswordVisible = !_isPasswordVisible; // Toggle la visibilité
                              });
                            },
                          ),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 24.0),
                    _isLoading
                        ? const SpinKitFadingCircle(
                            color:
                                Colors.yellow, // Spinner jaune pour contraster
                            size: 50.0,
                          )
                        : ElevatedButton(
                            onPressed: _login,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.yellow,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 50, vertical: 15),
                            ),
                            child: const Text(
                              'Se connecter',
                              style: TextStyle(color: Colors.black),
                            ),
                          ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
