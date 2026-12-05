import 'dart:async';

import 'package:radioaktywne/extensions/extensions.dart';
import 'package:radioaktywne/models/ramowka_info.dart';
import 'package:radioaktywne/resources/fetch_utils.dart';
import 'package:radioaktywne/resources/ra_links.dart';

/// A convenient wrapper around [fetchList] for fetching all of Ramowka.
Future<Iterable<Ramowka>> fetchRamowka() => fetchRAModelList<Ramowka>(
      Uri.https(
        RaApi.baseUrl,
        RaApi.endpoints.event,
        {'page': 1, 'per_page': 100}.valuesToString(),
      ),
      RamowkaFactory(),
    );
