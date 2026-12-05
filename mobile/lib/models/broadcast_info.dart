import 'package:radioaktywne/models/ra_json_utils.dart';
import 'package:radioaktywne/models/ra_media.dart';
import 'package:radioaktywne/models/ra_model.dart';

class Broadcast extends RAModelWithImage {
  const Broadcast({
    required super.id,
    required super.image,
    required this.title,
    required this.description,
  });

  final String title;
  final String description;

  String get thumbnailPath => image.smallest;
  String get imagePath => image.largest;
}

class BroadcastFactory extends RAModelWithImageFactory<Broadcast> {
  @override
  Broadcast fromJson(Json json, Json? imageJson) => Broadcast(
        id: json['id'] as int,
        title: json['acf']['title'] as String,
        description: json['acf']['description'] as String,
        image: RAImage.fromJson(json, imageJson),
      );
}
