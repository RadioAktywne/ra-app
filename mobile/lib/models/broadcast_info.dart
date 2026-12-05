import 'package:audio_service/audio_service.dart';
import 'package:flutter/cupertino.dart';
import 'package:radioaktywne/extensions/extensions.dart';

import '../resources/ra_links.dart';

class BroadcastInfo {
  BroadcastInfo({
    required this.id,
    required this.title,
    required this.thumbnailPath,
    required this.fullImagePath,
    required this.recordingPath,
    required this.description,
    required this.duration,
  });

  BroadcastInfo.fromJson(Map<String, dynamic> jsonData)
      : id = jsonData['id'] as int,
        title = jsonData['acf']['title'] as String,
        thumbnailPath = (jsonData['_embedded']?['wp:featuredmedia']?[0]
                ['media_details']['sizes']['thumbnail']?['source_url'] ??
            jsonData['_embedded']?['wp:featuredmedia']?[0]['media_details']
                ['sizes']['full']['source_url'] ??
            RaApi.defaultImageUrl) as String,
        // mediumLarge = (jsonData['_embedded']['wp:featuredmedia']?[0]['media_details']['sizes']['medium_large']
        // ?['source_url'] ??
        //     jsonData['_embedded']['wp:featuredmedia']?[0]['media_details']['sizes']['full']['source_url'] ??
        //     RaApi.defaultImageUrl) as String,
        fullImagePath = (jsonData['_embedded']?['wp:featuredmedia']?[0]
                ['media_details']['sizes']['full']['source_url'] ??
            RaApi.defaultImageUrl) as String,
        recordingPath = jsonData['acf']['file'].toString(),
        duration = Duration.zero,
        description = jsonData['acf']['description'] as String;

  BroadcastInfo.empty()
      : id = -1,
        title = '',
        thumbnailPath = '',
        fullImagePath = '',
        recordingPath = '',
        description = '',
        duration = Duration.zero;

  final int id;
  final String title;
  String thumbnailPath;
  String fullImagePath;
  String recordingPath;
  String description;
  Duration duration;

  MediaItem getMediaItem(BuildContext context) => MediaItem(
        id: recordingPath,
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
  recordingPath=$recordingPath,
  description=$description,
  duration=$duration,
  description=$description,
}''';
  }
}
