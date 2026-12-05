import 'package:radioaktywne/models/ra_json_utils.dart';

abstract class RAMedia {
  const RAMedia({required this.id});
  final int id;
}

class RARecording extends RAMedia {
  const RARecording._({
    required super.id,
    required this.path,
    required this.duration,
  });

  factory RARecording.fromJson(Json recordingJson) => RARecording._(
        id: recordingJson['id'] as int,
        path: recordingJson['source_url'] as String,
        duration: Duration(
          seconds: recordingJson['media_details']['length'] as int,
        ),
      );

  /// Checks if a JSON describes a recording assets.
  static bool isRecording(Json json) {
    final mimeType = json['mime_type'] as String?;
    return mimeType != null && mimeType == 'audio/mpeg';
  }

  /// Returns the remote recording's ID.
  ///
  /// This method assumes that `infoJson` contains a recording.
  static int recordingId(Json infoJson) => infoJson['acf']['file'] as int;

  final String path;
  final Duration duration;
}

class RAImage extends RAMedia {
  const RAImage._({required super.id, required List<_RAImageSizes> sizes})
      : _sizes = sizes;

  factory RAImage.fromJson(Json json, Json? imageJson) {
    final primaryImage = embeddedImage(json);
    final fallbackImage = imageJson;

    if (primaryImage != null) {
      return RAImage._(
        id: (primaryImage['id'] ?? 0) as int,
        sizes: _parseSizes(primaryImage),
      );
    }

    return RAImage._(
      id: (fallbackImage?['id'] ?? 0) as int,
      sizes: _parseSizes(fallbackImage),
    );
  }

  /// An empty image - for when the image doesn't exist.
  ///
  /// This will return the default image from assets in both `smallest` and
  /// `largest` getters.
  RAImage.empty()
      : _sizes = [],
        super(id: -1);

  /// Returns the remote image's ID, if it exists.
  static int? remoteImageId(Json infoJson) {
    final acf = infoJson['acf'];
    if (acf == null || acf is! Json) {
      return null;
    }
    final maybeId = acf['image'];
    return (maybeId is String || maybeId == null) ? null : maybeId as int;
  }

  /// Returns embedded image if it exists, null otherwise
  static Json? embeddedImage(Json infoJson) =>
      infoJson['_embedded']?['wp:featuredmedia']?[0] as Json?;

  /// Parses the media JSON into a list of images.
  static List<_RAImageSizes> _parseSizes(Json? mediaJson) {
    if (mediaJson?['media_details']?['sizes'] == null) {
      return [];
    }

    final sizes = <({int filesize, String url})>[];
    final sizesJson = mediaJson!['media_details']['sizes'] as Json;

    for (final sizeName in sizesJson.keys.toList()) {
      final sizeJson = sizesJson[sizeName] as Json;
      final filesize = (sizeJson['width'] as int) * (sizeJson['height'] as int);
      final url = sizeJson['source_url'] as String;
      sizes.add((filesize: filesize, url: url));
    }

    sizes.sort((a, b) => a.filesize.compareTo(b.filesize));

    return sizes;
  }

  /// Checks if a JSON describes an image asset
  static bool _isImage(Json? json) =>
      json != null &&
      (json['mime_type'] == 'image/jpeg' ||
          json['mime_type'] == 'image/png' ||
          json['mime_type'] == 'image/webp');

  final List<_RAImageSizes> _sizes;

  /// The smallest size of an image asset available.
  String get smallest =>
      _sizes.isEmpty ? 'assets/defaultMedia.png' : _sizes.first.url;

  /// The largest size of an image asset available.
  String get largest =>
      _sizes.isEmpty ? 'assets/defaultMedia.png' : _sizes.last.url;
}

typedef _RAImageSizes = ({int filesize, String url});
