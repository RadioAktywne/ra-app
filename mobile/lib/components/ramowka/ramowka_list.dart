import 'dart:async';
import 'dart:math';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:logging/logging.dart';
import 'package:radioaktywne/components/ra_list_widget.dart';
import 'package:radioaktywne/components/ramowka/fetch_ramowka.dart';
import 'package:radioaktywne/components/utility/ra_progress_indicator.dart';
import 'package:radioaktywne/components/utility/ra_splash.dart';
import 'package:radioaktywne/components/utility/refreshable_fetch_widget.dart';
import 'package:radioaktywne/extensions/extensions.dart';
import 'package:radioaktywne/models/ramowka_info.dart';
import 'package:radioaktywne/pages/ra_error_page.dart';
import 'package:radioaktywne/ra_logger.dart';
import 'package:radioaktywne/resources/day.dart';
import 'package:radioaktywne/resources/ra_page_constraints.dart';
import 'package:radioaktywne/router/ra_routes.dart';

/// Widget representing a list of Ramowka entries.
class RamowkaList extends StatelessWidget {
  const RamowkaList({
    super.key,
    this.timeout = const Duration(seconds: 7),
    this.rows = 7,
    this.rowHeight = RaPageConstraints.ramowkaListRowHeight,
    this.scrollPhysics,
  });

  /// Timeout for the fetching function.
  final Duration timeout;

  /// Number of rows
  final int rows;

  /// Single row's height
  final double rowHeight;

  final ScrollPhysics? scrollPhysics;

  double get height => rows * rowHeight;

  static String get _currentTime =>
      DateFormat(DateFormat.HOUR24_MINUTE).format(DateTime.now());

  static bool _timeChecks(Ramowka e) =>
      _currentTime.compareTo(e.startTime) <= 0 ||
      _currentTime.compareTo(e.endTime) <= 0;

  Future<List<Ramowka>> _fetchRamowka() async {
    try {
      final data = await fetchRamowka();

      final ramowka = _parseRamowka(
        data,
        Day.today(),
        additionalChecks: _timeChecks,
      );

      return _completeRamowka(data, ramowka);
    } on TimeoutException catch (e, stackTrace) {
      RALogger.log(Level.WARNING, '$stackTrace: $e');
      return [];
    }
  }

  /// Adds [Ramowka] entries from the next day
  /// if it's past 20:00, or empty [Ramowka] elements
  /// to complete [ramowka] to [rows] number of elements.
  List<Ramowka> _completeRamowka(
    Iterable<Ramowka> data,
    List<Ramowka> ramowka,
  ) {
    final ramowkaTomorrow =
        (ramowka.length < rows && _currentTime.compareTo('20:00') >= 0)
            ? _parseRamowka(data, Day.tomorrow())
            : <Ramowka>[];

    final times = rows - ramowka.length;
    var i = 0;
    for (i = 0; i < min(times, ramowkaTomorrow.length); i++) {
      ramowka.add(ramowkaTomorrow[i]);
    }
    for (i = ramowkaTomorrow.length; i < times; i++) {
      ramowka.add(Ramowka.empty());
    }

    return ramowka;
  }

  /// Parse data to a list of current and future
  /// [Ramowka] entries from the current day.
  List<Ramowka> _parseRamowka(
    Iterable<Ramowka> data,
    Day day, {
    bool Function(Ramowka)? additionalChecks,
  }) =>
      data
          .where((e) => e.day == day)
          .where(additionalChecks ?? (_) => true)
          .sorted();

  @override
  Widget build(BuildContext context) {
    return RefreshableFetchWidget(
      defaultData: const <Ramowka>[],
      onFetch: _fetchRamowka,
      hasData: (ramowka) => ramowka?.isNotEmpty ?? false,
      loadingBuilder: (context, snapshot) => SizedBox(
        height: height,
        child: const RaProgressIndicator(),
      ),
      errorBuilder: (context) => SizedBox(
        height: height,
        child: const RaErrorPage(),
      ),
      builder: (context, ramowkaInfoList) => RaListWidget(
        itemCount: rows,
        rowHeight: rowHeight,
        scrollPhysics: scrollPhysics,
        items: ramowkaInfoList
            .map(
              (ramowkaInfo) => RamowkaListItem(
                info: ramowkaInfo,
                rowHeight: rowHeight,
              ),
            )
            .toList(),
      ),
    );
  }
}

/// A single [RamowkaList] entry widget.
class RamowkaListItem extends StatelessWidget {
  const RamowkaListItem({
    super.key,
    required this.info,
    required this.rowHeight,
  });

  final Ramowka info;
  final double rowHeight;

  @override
  Widget build(BuildContext context) {
    assert(rowHeight != 0);
    return Padding(
      padding: const EdgeInsets.only(left: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            flex: 6,
            child: RaSplash(
              onPressed: () => context.push(
                RaRoutes.broadcastId(info.broadcastId),
              ),
              child: Text(
                info.title,
                style: context.textStyles.textSmallWhite,
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
          ),
          Flexible(
            child: Text(
              info.startTime,
              style: context.textStyles.textSmallWhite,
            ),
          ),
        ],
      ),
    );
  }
}
