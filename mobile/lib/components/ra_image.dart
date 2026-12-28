import 'dart:ui';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:lru/lru.dart';
import 'package:radioaktywne/components/utility/ra_progress_indicator.dart';
import 'package:radioaktywne/extensions/extensions.dart';
import 'package:radioaktywne/network/http.dart';

class RAImageWidget extends StatelessWidget {
  const RAImageWidget({
    super.key,
    required this.imageUrl,
  });

  const RAImageWidget.empty({super.key}) : imageUrl = _defaultImageUrl;

  static const _defaultImageUrl = 'assets/defaultMedia.png';

  /// network link, `file://` or even `assets/`
  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    return imageUrl.startsWith('assets/')
        ? Image.asset(
            imageUrl,
            fit: BoxFit.cover,
          )
        : Image(
            image: RaNetworkImageProvider(url: imageUrl),
            fit: BoxFit.cover,
            loadingBuilder: (context, child, loadingProgress) =>
                loadingProgress == null
                    ? FittedBox(
                        fit: BoxFit.fitWidth,
                        clipBehavior: Clip.hardEdge,
                        child: child,
                      )
                    : Container(
                        color: context.colors.backgroundDarkSecondary,
                        child: const RaProgressIndicator(),
                      ),
            errorBuilder: (context, child, loadingProgress) => Center(
              child: Image.asset(_defaultImageUrl),
            ),
          );
  }
}

class RaNetworkImageProvider extends ImageProvider<RaNetworkImageProvider> {
  const RaNetworkImageProvider({
    required this.url,
  });

  final String url;

  /// Cache for fetched images
  ///
  /// TODO: adjust size
  static final _cache = LruCache<String, Uint8List>(32);

  @override
  Future<RaNetworkImageProvider> obtainKey(
    ImageConfiguration configuration,
  ) {
    return SynchronousFuture<RaNetworkImageProvider>(this);
  }

  @override
  ImageStreamCompleter loadImage(
    RaNetworkImageProvider key,
    ImageDecoderCallback decode,
  ) {
    return MultiFrameImageStreamCompleter(
      codec: _loadAsync(key, decode),
      scale: 1,
    );
  }

  Future<Codec> _loadAsync(
    RaNetworkImageProvider key,
    ImageDecoderCallback decode,
  ) async {
    if (_cache[url] case final Uint8List stashed) {
      return decode(await ImmutableBuffer.fromUint8List(stashed));
    }

    final response = await raHttpClient.get<List<int>>(
      key.url,
      options: Options(responseType: ResponseType.bytes),
    );

    if (response.data == null) {
      throw Exception('Failed to load image: ${key.url}');
    }

    final bytes = Uint8List.fromList(response.data!);
    _cache[key.url] = bytes;
    return decode(await ImmutableBuffer.fromUint8List(bytes));
  }

  @override
  bool operator ==(Object other) =>
      other is RaNetworkImageProvider && other.url == url;

  @override
  int get hashCode => url.hashCode;
}
