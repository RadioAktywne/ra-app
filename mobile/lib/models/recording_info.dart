import 'package:audio_service/audio_service.dart';
import 'package:flutter/widgets.dart';
import 'package:radioaktywne/extensions/extensions.dart';
import 'package:radioaktywne/models/ra_json_utils.dart';
import 'package:radioaktywne/models/ra_media.dart';
import 'package:radioaktywne/models/ra_model.dart';

class Recording extends RecordingThumbnail {
  const Recording({
    required super.id,
    required super.title,
    required super.description,
    required super.image,
    required this.recording,
  });

  final RARecording recording;

  String get imagePath => image.largest;
  Duration get duration => recording.duration;

  MediaItem getMediaItem(BuildContext context) => MediaItem(
        id: recording.path,
        title: title,
        artist: context.l10n.noStreamTitle,
        duration: recording.duration,
        artUri: Uri.parse(imagePath),
        extras: {'description': description},
      );
}

class RecordingThumbnail extends RAModelWithImage {
  const RecordingThumbnail({
    required super.id,
    required this.title,
    required this.description,
    required super.image,
  });

  final String title;
  final String description;

  String get thumbnailPath => image.smallest;
}

class RecordingFactory extends RAModelWithImageAndRecordingFactory<Recording> {
  const RecordingFactory();

  @override
  Recording fromJson(Json json, Json? imageJson, Json recordingJson) {
    final rt = const RecordingThumbnailFactory().fromJson(json, imageJson);
    return Recording(
      id: rt.id,
      title: rt.title,
      description: rt.description,
      image: rt.image,
      recording: RARecording.fromJson(recordingJson),
    );
  }
}

class RecordingThumbnailFactory
    extends RAModelWithImageFactory<RecordingThumbnail> {
  const RecordingThumbnailFactory();

  @override
  RecordingThumbnail fromJson(Json json, Json? imageJson) => RecordingThumbnail(
        id: json['id'] as int,
        title: json['acf']['title'] as String,
        description: json['acf']['description'] as String,
        image: RAImage.fromJson(json, imageJson),
      );
}
