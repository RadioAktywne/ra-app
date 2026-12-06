import 'package:audio_service/audio_service.dart';
import 'package:flutter/cupertino.dart';
import 'package:radioaktywne/extensions/extensions.dart';

class BroadcastInfo {
  BroadcastInfo({
    required this.id,
    required this.title,
    required this.thumbnailPath,
    required this.fullImagePath,
    required this.description,
    required this.duration,
  });

  BroadcastInfo.fromJson(Map<String, dynamic> jsonData)
      : id = jsonData['id'] as int,
        title = jsonData['acf']['title'] as String,
        thumbnailPath = jsonData['acf']['image'].toString(),
        fullImagePath = jsonData['acf']['image'].toString(),
        duration = Duration.zero,
        description = jsonData['acf']['description'] as String;

  BroadcastInfo.empty()
      : id = -1,
        title = '',
        thumbnailPath = '',
        fullImagePath = '',
        description = '',
        duration = Duration.zero;

  final int id;
  final String title;
  String thumbnailPath;
  String fullImagePath;
  String description;
  Duration duration;

  MediaItem getMediaItem(BuildContext context) => MediaItem(
        id: id.toString(),
        title: title,
        artist: context.l10n.noStreamTitle,
        duration: duration,
        artUri: Uri.parse(thumbnailPath),
        extras: {'description': description},
      );

  bool get isNotEmpty => id != -1;

  @override
  String toString() {
    return '''
BroadcastInfo {
  id=$id,
  title=$title,
  thumbnailPath=$thumbnailPath,
  fullImagePath=$fullImagePath,
  description=$description,
  duration=$duration,
  description=$description,
}''';
  }
}
