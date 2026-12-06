import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:leancode_hooks/leancode_hooks.dart';
import 'package:logging/logging.dart';
import 'package:radioaktywne/components/utility/lazy_loaded_grid_view.dart';
import 'package:radioaktywne/extensions/extensions.dart';
import 'package:radioaktywne/models/broadcast_info.dart';
import 'package:radioaktywne/ra_logger.dart';
import 'package:radioaktywne/resources/fetch_data.dart';
import 'package:radioaktywne/resources/ra_links.dart';
import 'package:radioaktywne/router/ra_routes.dart';

/// Allows browsing the RA recordings.
class BroadcastsPage extends HookWidget {
  const BroadcastsPage({
    super.key,
    this.perPage = 8,
  });

  final int perPage;

  Uri _allBroadcastsUrl(int page) => Uri.https(
        RaApi.baseUrl,
        RaApi.endpoints.broadcasts,
        {
          'embed': true.toString(),
          'page': page.toString(),
          'per_page': perPage.toString(),
        }.valuesToString(),
      );

  Uri _singleBroadcastUrl(String id) =>
      Uri.https(RaApi.baseUrl, '${RaApi.endpoints.media}/$id');

  Future<List<BroadcastInfo>> fetchPage(int page) async {
    final pageUrl = _allBroadcastsUrl(page);
    final broadcasts = await fetchList(pageUrl, BroadcastInfo.fromJson);

    final broadcastDetails = {for (final br in broadcasts) br.id: br};
    // small data redundancy, should be offset by increase in search speed

    final thumbnailFutures = broadcasts.map((broadcast) {
      Future<void> fetchThumbnail() async {
        try {
          final thumbnailPath = broadcast.thumbnailPath.isEmpty
              ? ''
              : await fetchObject(
                  _singleBroadcastUrl(broadcast.thumbnailPath),
                  // Get image in 'medium_large' size if it exists, else full size
                  (jsonData) => ((jsonData['media_details']['sizes']
                              ['medium_large'] ??
                          jsonData['media_details']['sizes']
                              ['full'])['source_url'] ??
                      RaApi.defaultImageUrl) as String,
                );

          broadcastDetails.update(
            broadcast.id,
            (details) => details..thumbnailPath = thumbnailPath,
          );
        } catch (e, stackTrace) {
          // TODO: just skip faulty audition?
          RALogger.log(Level.WARNING, '$stackTrace: $e');
        }
      }

      return fetchThumbnail();
    });

    // Await all asynchronous calls at the same time
    await Future.wait(thumbnailFutures);

    return broadcastDetails.values.toList();
  }

  @override
  Widget build(BuildContext context) {
    return LazyLoadedGridView(
      fetchPage: fetchPage,
      itemBuilder: (broadcast) => LazyLoadedGridViewItem(
        title: broadcast.title,
        thumbnailPath: broadcast.thumbnailPath,
      ),
      onItemTap: (recording, index) => context.push(
        RaRoutes.broadcastId(recording.id),
        extra: recording,
      ),
    );
  }
}
