import 'package:radioaktywne/models/ra_json_utils.dart';
import 'package:radioaktywne/models/ra_media.dart';
import 'package:radioaktywne/models/ra_model.dart';

class Article extends RAModelWithImage {
  const Article({
    required super.id,
    required super.image,
    required this.title,
    required this.content,
  });

  String get thumbnailPath => image.smallest;
  String get imagePath => image.largest;

  final String title;
  final String content;
}

class ArticleFactory extends RAModelWithImageFactory<Article> {
  @override
  Article fromJson(Json json, Json? imageJson) => Article(
        id: json['id'] as int,
        title: json['title']['rendered'] as String,
        content: json['content']['rendered'] as String,
        image: RAImage.fromJson(json, imageJson),
      );
}
