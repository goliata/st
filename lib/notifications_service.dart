// import 'dart:io';
// import 'package:flutter/foundation.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// import 'package:flutter_web_notification_platform/flutter_web_notification_platform.dart' as notifs;
// import 'package:hive_flutter/hive_flutter.dart';
// import 'package:savonnerie_admin/database/commandes_model.dart';

// class NotificationsService {
//   final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin;
// final notificationPlatform = ;
//   NotificationsService(this.flutterLocalNotificationsPlugin);
  

//   // Fonction d'initialisation pour Android
//   Future<void> initializeAndroidNotifications() async {
//     const AndroidInitializationSettings initializationSettingsAndroid =
//         AndroidInitializationSettings('@mipmap/ic_launcher');
//     final InitializationSettings initializationSettings = InitializationSettings(
//       android: initializationSettingsAndroid,
//     );

//     await flutterLocalNotificationsPlugin.initialize(initializationSettings);
//   }

//   // Fonction d'initialisation pour le Web
//   Future<void> initializeWebNotifications() async {
//     flutterWebNotifications = FlutterWebNotifications();
//     await flutterWebNotifications.initialize();
//   }

//   // Fonction pour afficher une notification locale sur Android
//   Future<void> showAndroidNotification(String message) async {
//     const androidDetails = AndroidNotificationDetails(
//       'commande_channel',
//       'Commande Notifications',
//       importance: Importance.high,
//       priority: Priority.high,
//     );

//     const notificationDetails = NotificationDetails(
//       android: androidDetails,
//     );

//     await flutterLocalNotificationsPlugin.show(
//       0,
//       'Nouvelle Commande',
//       message,
//       notificationDetails,
//       payload: 'commande_data',
//     );
//   }

//   // Fonction pour afficher une notification locale sur Web
//   Future<void> showWebNotification(String message) async {
//     if (kIsWeb) {
//       await flutterWebNotifications.showNotification(
//         title: 'Nouvelle Commande',
//         body: message,
//       );
//     }
//   }

//   // Fonction pour écouter les ajouts dans la box Hive
//   Future<void> listenForNewCommandes() async {
//     var commandesBox = await Hive.openBox<Commande>('commandesBox');
//     commandesBox.listenable().addListener(() {
//       final newCommandes = commandesBox.values.toList();
//       if (newCommandes.isNotEmpty) {
//         final latestCommande = newCommandes.last;
//         // Vérifier si c'est une nouvelle commande
//         if (latestCommande.id != commandesBox.length - 1) {
//           String message = 'Une nouvelle commande est arrivée : ${latestCommande.commentaire}';
          
//           // Afficher la notification en fonction de la plateforme
//           if (Platform.isAndroid) {
//             showAndroidNotification(message);
//           } else if (kIsWeb) {
//             showWebNotification(message);
//           }
//         }
//       }
//     });
//   }

//   // Méthode pour démarrer la logique de notification
//   Future<void> startListening() async {
//     if (Platform.isAndroid) {
//       await initializeAndroidNotifications();
//     } else if (kIsWeb) {
//       await initializeWebNotifications();
//     }
//     await listenForNewCommandes();
//   }
// }
