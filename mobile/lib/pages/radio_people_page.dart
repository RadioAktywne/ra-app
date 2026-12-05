import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:leancode_hooks/leancode_hooks.dart';
import 'package:radioaktywne/components/utility/lazy_loaded_grid_view.dart';
import 'package:radioaktywne/extensions/extensions.dart';
import 'package:radioaktywne/models/radio_person_info.dart';
import 'package:radioaktywne/resources/fetch_utils.dart';
import 'package:radioaktywne/resources/ra_links.dart';
import 'package:radioaktywne/router/ra_routes.dart';

class RadioPeoplePage extends HookWidget {
  const RadioPeoplePage({
    super.key,
    this.perPage = 8,
  });

  final int perPage;

  Uri _radioPeopleUrls(int page) => Uri.https(
        RaApi.baseUrl,
        RaApi.endpoints.people,
        {'page': page.toString(), 'per_page': perPage.toString()}
            .valuesToString(),
      );

  @override
  Widget build(BuildContext context) {
    return LazyLoadedGridView(
      fetchPage: (page) => fetchRAModelList<RadioPerson>(
        _radioPeopleUrls(page),
        RadioPersonFactory(),
      ),
      itemBuilder: (radioPerson) => LazyLoadedGridViewItem(
        title: radioPerson.title,
        thumbnailPath: radioPerson.thumbnailPath,
      ),
      onItemTap: (radioPerson, index) =>
          context.push(RaRoutes.radioPersonId(radioPerson.id)),
    );
  }
}
