import 'package:radioaktywne/extensions/extensions.dart';
import 'package:radioaktywne/models/ra_json_utils.dart';
import 'package:radioaktywne/models/ra_model.dart';
import 'package:radioaktywne/resources/resources.dart';

class Ramowka extends RAModel implements Comparable<Ramowka> {
  const Ramowka({
    required super.id,
    required this.title,
    required this.startTime,
    required this.endTime,
    required this.day,
    required this.broadcastId,
  });

  Ramowka.empty()
      : title = '',
        startTime = '',
        endTime = '',
        day = Day.today(),
        broadcastId = -1,
        super(id: -1);

  final String title;
  final String startTime;
  final String endTime;
  final Day day;
  final int broadcastId;

  @override
  int compareTo(Ramowka other) => startTime.compareTo(other.startTime);
}

class RamowkaFactory extends RAModelFactory<Ramowka> {
  @override
  Ramowka fromJson(Json json) => Ramowka(
        id: json['id'] as int,
        title: _parseTitle(json['title']['rendered'] as String),
        startTime: _parseTime(json['acf']['start_time'] as String),
        endTime: _parseTime(json['acf']['end_time'] as String),
        day: Day.fromString(json['acf']['day'] as String),
        broadcastId: json['acf']['show'] as int,
      );

  /// Parses time string to the required format
  static String _parseTime(String time) =>
      time.removeTrailing('0').removeTrailing(':');

  /// Parses title string to the required format
  ///
  /// TODO: get from l10n + decide if this should be done at all
  static String _parseTitle(String title) => htmlUnescape.convert(
        title
            .replaceFirst('(Replay)', ' - powtórka')
            .replaceFirst('(Live)', ''),
      );
}
