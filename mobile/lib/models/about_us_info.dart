import 'package:radioaktywne/models/ra_json_utils.dart';
import 'package:radioaktywne/models/ra_model.dart';

class AboutUs extends RAModel {
  const AboutUs({
    required super.id,
    required this.title,
    required this.content,
  });

  final String title;
  final String content;
}

class AboutUsFactory extends RAModelFactory<AboutUs> {
  @override
  AboutUs fromJson(Json json) => AboutUs(
        id: json['id'] as int,
        title: json['title']['rendered'] as String,
        content: json['content']['rendered'] as String,
      );
}
