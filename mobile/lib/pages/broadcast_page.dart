import 'package:flutter/material.dart';
import 'package:radioaktywne/models/broadcast_info.dart';
import 'package:radioaktywne/pages/templates/ra_page_template.dart';
import 'package:radioaktywne/resources/fetch_utils.dart';
import 'package:radioaktywne/resources/ra_links.dart';

/// Page displaying a single broadcast.
class BroadcastPage extends StatelessWidget {
  const BroadcastPage({super.key, required this.id});

  final int id;

  @override
  Widget build(BuildContext context) {
    return RaPageTemplate(
      onFetch: () => fetchRAModel<Broadcast>(
          Uri.https(RaApi.baseUrl, '${RaApi.endpoints.broadcasts}/$id'),
          BroadcastFactory()),
      itemBuilder: (broadcast) => RaPageTemplateItem(
        imagePath: broadcast.imagePath,
        title: broadcast.title,
        content: broadcast.description,
      ),
    );
  }
}
