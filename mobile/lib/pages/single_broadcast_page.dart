import 'package:flutter/material.dart';
import 'package:logging/logging.dart';
import 'package:radioaktywne/models/broadcast_info.dart';
import 'package:radioaktywne/pages/templates/ra_page_template.dart';
import 'package:radioaktywne/ra_logger.dart';
import 'package:radioaktywne/resources/fetch_data.dart';
import 'package:radioaktywne/resources/ra_links.dart';

/// Page displaying a single article.
class SingleBroadcastPage extends StatelessWidget {
  const SingleBroadcastPage({
    super.key,
    required this.broadcast,
  });

  final BroadcastInfo broadcast;

  Future<BroadcastInfo> fetchRecordingDetails() async {
    if (int.tryParse(broadcast.fullImagePath) != null) {
      try {
        broadcast.fullImagePath = await fetchObject(
          Uri.https(
            RaApi.baseUrl,
            '${RaApi.endpoints.media}/${broadcast.fullImagePath}',
          ),
          (jsonData) => jsonData['media_details']['sizes']['full']['source_url']
              as String,
        );
      } catch (e, stackTrace) {
        broadcast.fullImagePath = 'assets/defaultMedia.png';
        RALogger.log(Level.WARNING, '$stackTrace: $e');
      }
    }
    return Future.value(broadcast);
  }

  @override
  Widget build(BuildContext context) {
    return RaPageTemplate<BroadcastInfo>(
      onFetch: fetchRecordingDetails,
      defaultData: BroadcastInfo.empty(),
      hasData: (broadcast) => broadcast.isNotEmpty,
      itemBuilder: (broadcast) => RaPageTemplateItem(
        imagePath: broadcast.fullImagePath,
        title: broadcast.title,
        content: broadcast.description,
      ),
    );
  }
}
