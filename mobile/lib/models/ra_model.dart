import 'package:radioaktywne/models/ra_json_utils.dart';
import 'package:radioaktywne/models/ra_media.dart';

abstract class RAModel {
  const RAModel({required this.id});

  final int id;
}

abstract class RAModelWithImage extends RAModel {
  const RAModelWithImage({required super.id, required this.image});

  final RAImage image;
}

sealed class RAFactory {
  const RAFactory();
}

abstract class RAModelFactory<T extends RAModel> extends RAFactory {
  const RAModelFactory();

  T fromJson(Json json);
}

abstract class RAModelWithImageFactory<T extends RAModelWithImage>
    extends RAFactory {
  const RAModelWithImageFactory();

  T fromJson(Json json, Json? imageJson);
}

abstract class RAModelWithImageAndRecordingFactory<T extends RAModelWithImage>
    extends RAFactory {
  const RAModelWithImageAndRecordingFactory();

  T fromJson(Json json, Json? imageJson, Json recordingJson);
}
