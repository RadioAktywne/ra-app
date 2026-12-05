import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:leancode_hooks/leancode_hooks.dart';
import 'package:radioaktywne/components/utility/lazy_loaded_grid_view.dart';
import 'package:radioaktywne/extensions/extensions.dart';
import 'package:radioaktywne/models/recording_info.dart';
import 'package:radioaktywne/resources/fetch_utils.dart';
import 'package:radioaktywne/resources/ra_links.dart';
import 'package:radioaktywne/router/ra_routes.dart';

/// Allows browsing the RA recordings.
class RecordingsPage extends HookWidget {
  const RecordingsPage({
    super.key,
    this.perPage = 8,
  });

  final int perPage;

  Uri _recordingsPageUrl(int page) => Uri.https(
        RaApi.baseUrl,
        RaApi.endpoints.recording,
        {'page': page, 'per_page': perPage}.valuesToString(),
      );

  Uri _recordingUrl(String id) =>
      Uri.https(RaApi.baseUrl, '${RaApi.endpoints.media}/$id');

  @override
  Widget build(BuildContext context) {
    return LazyLoadedGridView(
      fetchPage: (page) => fetchRAModelList<RecordingThumbnail>(
          _recordingsPageUrl(page), const RecordingThumbnailFactory()),
      itemBuilder: (recording) => LazyLoadedGridViewItem(
        title: recording.title,
        thumbnailPath: recording.thumbnailPath,
      ),
      onItemTap: (recording, index) => context.push(
        RaRoutes.recordingId(recording.id),
        extra: recording,
      ),
    );
  }
}
