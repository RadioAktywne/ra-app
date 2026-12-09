import 'dart:async';

import 'package:flutter/material.dart';
import 'package:radioaktywne/extensions/extensions.dart';
import 'package:radioaktywne/models/about_us_info.dart';
import 'package:radioaktywne/pages/templates/ra_page_template.dart';
import 'package:radioaktywne/resources/fetch_utils.dart';
import 'package:radioaktywne/resources/ra_links.dart';
import 'package:radioaktywne/resources/resources.dart';

class AboutUsPage extends StatelessWidget {
  const AboutUsPage({super.key});

  static final _infoUrl = Uri.https(
    RaApi.baseUrl,
    RaApi.endpoints.about,
    {'_embed': true, 'page': 1, 'per_page': 1}.valuesToString(),
  );

  Future<AboutUs> _fetchAboutUs() async {
    final data = await fetchRAModelList<AboutUs>(
      _infoUrl,
      AboutUsFactory(),
    );
    return data.first;
  }

  @override
  Widget build(BuildContext context) {
    return RaPageTemplate(
      onFetch: _fetchAboutUs,
      itemBuilder: (aboutUs) => RaPageTemplateItem(
        imagePath: 'assets/RA_logo/RA_logo_square_2500px.png',
        title: aboutUs.title,
        content: '<b>${aboutUs.content}</b>',
      ),
    );
  }
}
