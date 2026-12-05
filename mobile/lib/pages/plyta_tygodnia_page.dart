import 'package:flutter/material.dart';
import 'package:radioaktywne/extensions/extensions.dart';
import 'package:radioaktywne/models/plyta_tygodnia_info.dart';
import 'package:radioaktywne/pages/templates/ra_page_template.dart';
import 'package:radioaktywne/resources/fetch_utils.dart';
import 'package:radioaktywne/resources/ra_links.dart';
import 'package:radioaktywne/resources/resources.dart';

class PlytaTygodniaPage extends StatelessWidget {
  const PlytaTygodniaPage({super.key});

  static final _url = Uri.https(
    RaApi.baseUrl,
    RaApi.endpoints.album,
    {
      'page': 1,
      'per_page': 1,
    }.valuesToString(),
  );

  @override
  Widget build(BuildContext context) {
    return RaPageTemplate(
      onFetch: () async {
        final recordings =
            await fetchRAModelList<PlytaTygodnia>(_url, PlytaTygodniaFactory());
        return recordings.first;
      },
      itemBuilder: (plytaTygodnia) => RaPageTemplateItem(
        imagePath: plytaTygodnia.imagePath,
        title: '${plytaTygodnia.artist} - ${plytaTygodnia.title}',
        content: plytaTygodnia.description,
      ),
    );
  }
}
