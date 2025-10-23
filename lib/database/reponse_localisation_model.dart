import 'package:hive/hive.dart';

part 'reponse_localisation_model.g.dart';

@HiveType(typeId: 13)
class ReponseLocalisation {
  @HiveField(0)
  final int id;
  @HiveField(1)
  final int sondage;
  @HiveField(2)
  final double latitude;
  @HiveField(3)
  final double longitude;
  @HiveField(4)
  final String? localisation;
  @HiveField(5)
  final int agentId;
  @HiveField(6)
  final String agentPrenom;

  ReponseLocalisation({
    required this.id,
    required this.sondage,
    required this.latitude,
    required this.longitude,
    this.localisation,
    required this.agentId,
    required this.agentPrenom,
  });

  factory ReponseLocalisation.fromJson(Map<String, dynamic> json) {
    return ReponseLocalisation(
      id: json['id'],
      sondage: json['sondage'],
      latitude: json['latitude'],
      longitude: json['longitude'],
      localisation: json['localisation'],
      agentId: json['agent_id'],
      agentPrenom: json['agent_prenom'],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'sondage': sondage,
        'latitude': latitude,
        'longitude': longitude,
        'localisation': localisation,
      };

        Future<void> saveReponseLocalisation(Box<ReponseLocalisation> box) async {
    await box.put(id, this);
  }

}
