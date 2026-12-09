import 'package:radioaktywne/models/ra_json_utils.dart';
import 'package:radioaktywne/models/ra_media.dart';
import 'package:radioaktywne/models/ra_model.dart';

class RadioPerson extends RAModelWithImage {
  const RadioPerson({
    required super.id,
    required super.image,
    required this.name,
    required this.role,
    required this.description,
  });

  final String name;
  final String role;
  final String description;

  String get title => '$name ($role)';
  String get thumbnailPath => image.smallest;
  String get imagePath => image.largest;
}

class RadioPersonFactory extends RAModelWithImageFactory<RadioPerson> {
  @override
  RadioPerson fromJson(Json json, Json? imageJson) => RadioPerson(
        id: json['id'] as int,
        name: json['acf']['name'] as String,
        role: json['acf']['role'] as String,
        description: json['acf']['description'] as String,
        image: RAImage.fromJson(json, imageJson),
      );
}
