import 'dart:async';

import 'package:dio/dio.dart';
import 'package:lru/lru.dart';
import 'package:radioaktywne/models/ra_json_utils.dart';
import 'package:radioaktywne/models/ra_media.dart';
import 'package:radioaktywne/models/ra_model.dart';
import 'package:radioaktywne/network/http.dart';
import 'package:radioaktywne/resources/ra_links.dart';

const _jsonHeaders = {
  'Content-type': 'application/json',
  'Accept': 'application/json',
};

/// TODO: adjust (make global?)
const _fetchTimeout = Duration(seconds: 7);

/// Cache for JSON objects
///
/// TODO: adjust size
final _objectCache = LruCache<Uri, Object>(64);

/// Cache for JSON lists
///
/// TODO: adjust size
final _listCache = LruCache<Uri, List<Object>>(16);

Future<Json> _fetchJsonObject(
  Uri url, {
  Duration timeout = _fetchTimeout,
  Map<String, dynamic> headers = _jsonHeaders,
}) async {
  final response = await raHttpClient
      .getUri<dynamic>(url, options: Options(headers: headers))
      .timeout(timeout);

  return response.data as Json;
}

Future<List<dynamic>> _fetchJsonList(
  Uri url, {
  Duration timeout = _fetchTimeout,
  Map<String, dynamic> headers = _jsonHeaders,
}) async {
  final response = await raHttpClient
      .getUri<dynamic>(url, options: Options(headers: headers))
      .timeout(timeout);

  return response.data as List<dynamic>;
}

Future<Json?> _getOrFetchImageJson(Json infoJson) async {
  // return the embedded image if it exists...
  if (RAImage.embeddedImage(infoJson) case final Json imageJson) {
    return imageJson;
  }

  // ... otherwise: fetch it
  final imageId = RAImage.remoteImageId(infoJson);
  return imageId == null
      ? null
      : await _fetchJsonObject(
          Uri.https(RaApi.baseUrl, '${RaApi.endpoints.media}/$imageId'),
        );
}

Future<Json> _fetchRecordingJson(Json infoJson) {
  return _fetchJsonObject(
    Uri.https(
      RaApi.baseUrl,
      '${RaApi.endpoints.media}/${RARecording.recordingId(infoJson)}',
    ),
  );
}

Future<T> fetchRAModel<T extends RAModel>(
  Uri url,
  RAFactory modelFactory,
) async {
  if (_objectCache[url] case final T stashed) {
    return stashed;
  }

  final json = await _fetchJsonObject(url);

  final obj = switch (modelFactory) {
    final RAModelFactory f => f.fromJson(json),
    final RAModelWithImageFactory f => f.fromJson(
        json,
        await _getOrFetchImageJson(json),
      ),
    final RAModelWithImageAndRecordingFactory f => f.fromJson(
        json,
        await _getOrFetchImageJson(json),
        await _fetchRecordingJson(json),
      ),
  };

  _objectCache[url] = obj;
  return obj as T;
}

Future<List<T>> fetchRAModelList<T extends RAModel>(
  Uri url,
  RAFactory modelFactory,
) async {
  if (_listCache[url] case final List<T> stashed) {
    return stashed;
  }

  final jsonList = await _fetchJsonList(url);

  // Await all asynchronous calls at the same time
  final objs = await Future.wait(
    switch (modelFactory) {
      final RAModelFactory f => jsonList.map(
          (json) => Future.value(f.fromJson(json as Json) as T),
        ),
      final RAModelWithImageFactory f => jsonList.map(
          (json) => Future(() async => f.fromJson(
                json as Json,
                await _getOrFetchImageJson(json),
              ) as T),
        ),
      final RAModelWithImageAndRecordingFactory f => jsonList.map(
          (json) => Future(() async => f.fromJson(
                json as Json,
                await _getOrFetchImageJson(json),
                await _fetchRecordingJson(json),
              ) as T),
        ),
    },
  );

  _listCache[url] = objs;
  return objs;
}
