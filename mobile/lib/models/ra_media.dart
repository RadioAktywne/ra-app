import 'package:radioaktywne/models/ra_json_utils.dart';

abstract class RAMedia {
  const RAMedia({required this.id});

  // factory RAMedia.fromJson(Json json) => switch (json['mime_type']) {
  //       'audio/mpeg' => RARecording.fromJson(json),
  //       'image/jpeg' ||
  //       'image/png' ||
  //       'image/webp' =>
  //         RAImage.fromJson(json, null),
  //       _ => throw RAMediaException('Unknown media type: ${json['mime_type']}'),
  //     };

  final int id;
}

class RARecording extends RAMedia {
  const RARecording({
    required super.id,
    required this.path,
    required this.duration,
  });

  factory RARecording.fromJson(Json recordingJson) => RARecording(
        id: recordingJson['id'] as int,
        path: recordingJson['source_url'] as String,
        duration: Duration(
          seconds: recordingJson['media_details']['length'] as int,
        ),
      );

  static bool isRecording(Json json) {
    final mimeType = json['mime_type'] as String?;
    return mimeType != null && mimeType == 'audio/mpeg';
  }

  static int recordingId(Json infoJson) => infoJson['acf']['file'] as int;

  final String path;
  final Duration duration;
}

class RAImage extends RAMedia {
  const RAImage({required super.id, required List<RAImageSizes> sizes})
      : _sizes = sizes;

  factory RAImage.fromJson(Json json, Json? imageJson) {
    final primaryImage = embeddedImage(json);
    final fallbackImage = imageJson;

    if (primaryImage != null) {
      return RAImage(
        id: (primaryImage['id'] ?? 0) as int,
        sizes: parseSizes(primaryImage),
      );
    }

    return RAImage(
      id: (fallbackImage?['id'] ?? 0) as int,
      sizes: parseSizes(fallbackImage),
    );
  }

  RAImage.empty()
      : _sizes = [],
        super(id: -1);

  static int? remoteImageId(Json infoJson) {
    final acf = infoJson['acf'];
    if (acf == null || acf is! Json) {
      return null;
    }
    final val = infoJson['acf']?['image'];
    return (val is String || val == null) ? null : val as int;
  }

  /// Returns embedded image if it exists
  static Json? embeddedImage(Json infoJson) =>
      infoJson['_embedded']?['wp:featuredmedia']?[0] as Json?;

  static List<RAImageSizes> parseSizes(Json? mediaJson) {
    if (mediaJson?['media_details']?['sizes'] == null) {
      return [];
    }

    final sizes = <RAImageSizes>[];
    final sizesJson = mediaJson!['media_details']['sizes'] as Json;

    for (final sizeName in sizesJson.keys.toList()) {
      final sizeJson = sizesJson[sizeName] as Json;
      final filesize = (sizeJson['width'] as int) * (sizeJson['height'] as int);
      final url = sizeJson['source_url'] as String;
      sizes.add(RAImageSizes(filesize: filesize, url: url));
    }

    sizes.sort((a, b) => a.filesize.compareTo(b.filesize));

    return sizes;
  }

  static bool _isImage(Json? json) =>
      json != null &&
      (json['mime_type'] == 'image/jpeg' ||
          json['mime_type'] == 'image/png' ||
          json['mime_type'] == 'image/webp');

  final List<RAImageSizes> _sizes;

  String get smallest =>
      _sizes.isEmpty ? 'assets/defaultMedia.png' : _sizes.first.url;
  String get largest =>
      _sizes.isEmpty ? 'assets/defaultMedia.png' : _sizes.last.url;
}

class RAMediaException implements Exception {
  const RAMediaException(this.msg);

  final String msg;

  @override
  String toString() => 'RAMediaException: $msg';
}

class RAImageSizes {
  const RAImageSizes({required this.filesize, required this.url});

  final int filesize;
  final String url;
}
