import 'package:hive/hive.dart';

part 'reponse_texte_model.g.dart';

@HiveType(typeId: 11)
class ReponseTexte {
  @HiveField(0)
  final int id;
  @HiveField(1)
  final int sondage;
  @HiveField(2)
  final String? texte;
  @HiveField(3)
  final int agentId;
  @HiveField(4)
  final String agentPrenom;

  ReponseTexte({
    required this.id,
    required this.sondage,
    this.texte,
    required this.agentId,
    required this.agentPrenom,
  });

  factory ReponseTexte.fromJson(Map<String, dynamic> json) {
    return ReponseTexte(
      id: json['id'],
      sondage: json['sondage'],
      texte: json['texte'],
      agentId: json['agent_id'],
      agentPrenom: json['agent_prenom'],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'sondage': sondage,
        'texte': texte,
      };

        Future<void> saveReponseText(Box<ReponseTexte> box) async {
    await box.put(id, this);
  }

}
