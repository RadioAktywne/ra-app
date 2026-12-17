import 'package:flutter/material.dart';
import 'package:radioaktywne/models/radio_person_info.dart';
import 'package:radioaktywne/pages/templates/ra_page_template.dart';
import 'package:radioaktywne/resources/fetch_utils.dart';
import 'package:radioaktywne/resources/ra_links.dart';

/// Page displaying a single radio person.
class RadioPersonPage extends StatelessWidget {
  const RadioPersonPage({
    super.key,
    required this.id,
  });

  final int id;

  Uri get _uri => Uri.https(
        RaApi.baseUrl,
        RaApi.endpoints.person(id),
      );

  @override
  Widget build(BuildContext context) {
    return RaPageTemplate(
      onFetch: () => fetchRAModel<RadioPerson>(_uri, RadioPersonFactory()),
      itemBuilder: (person) => RaPageTemplateItem(
        imagePath: person.imagePath,
        title: person.title,
        content: person.description,
      ),
    );
  }
}
