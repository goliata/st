import 'package:hive/hive.dart';

part 'reponse_image_model.g.dart';

@HiveType(typeId: 12)
class ReponseImage {
  @HiveField(0)
  final int id;
  @HiveField(1)
  final int sondage;
  @HiveField(2)
  final String image;
  @HiveField(3)
  final int agentId;
  @HiveField(4)
  final String agentPrenom;

  ReponseImage({
    required this.id,
    required this.sondage,
    required this.image,
    required this.agentId,
    required this.agentPrenom,
  });

  factory ReponseImage.fromJson(Map<String, dynamic> json) {
    return ReponseImage(
      id: json['id'],
      sondage: json['sondage'],
      image: json['image'],
      agentId: json['agent_id'],
      agentPrenom: json['agent_prenom'],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'sondage': sondage,
        'image': image,
      };

        Future<void> saveReponseImage(Box<ReponseImage> box) async {
    await box.put(id, this);
  }

}
