import 'package:radioaktywne/models/ra_json_utils.dart';
import 'package:radioaktywne/models/ra_media.dart';
import 'package:radioaktywne/models/ra_model.dart';

class PlytaTygodnia extends RAModelWithImage {
  const PlytaTygodnia({
    required super.id,
    required this.artist,
    required this.title,
    required this.description,
    required super.image,
  });

  String get imagePath => image.largest;

  final String artist;
  final String title;
  final String description;
}

class PlytaTygodniaFactory extends RAModelWithImageFactory<PlytaTygodnia> {
  @override
  PlytaTygodnia fromJson(Json json, Json? imageJson) => PlytaTygodnia(
        id: json['id'] as int,
        artist: json['acf']['artist'] as String,
        title: json['acf']['title'] as String,
        description: json['acf']['description'] as String,
        image: RAImage.fromJson(json, imageJson),
      );
}
