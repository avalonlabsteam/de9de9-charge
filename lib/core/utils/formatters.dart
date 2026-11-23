import 'package:intl/intl.dart';

/// How amounts, dates and durations are written for the agent.
abstract final class Formatters {
  static final _grouping = NumberFormat('#,##0', 'en_US');
  static final _date = DateFormat('d MMM yyyy', 'fr');
  static final _dateTime = DateFormat("d MMM yyyy 'à' HH:mm", 'fr');
  static final _dayHeader = DateFormat('EEEE d MMMM', 'fr');
  static final _time = DateFormat('HH:mm', 'fr');
  static final _dayMonth = DateFormat('d MMM', 'fr');
  static final _apiDate = DateFormat('yyyy-MM-dd');
  static final _apiMonth = DateFormat('yyyy-MM');
  static final _month = DateFormat('MMMM yyyy', 'fr');

  /// `1000` → `1 000 DA` (no-break space, so it never wraps mid-number).
  static String money(int dzd) =>
      '${_grouping.format(dzd).replaceAll(',', ' ')} DA';

  /// `1500` → `1 500` (no currency).
  static String number(int value) =>
      _grouping.format(value).replaceAll(',', ' ');

  /// `18 déc. 2026`, in the phone's time zone.
  static String date(DateTime value) => _date.format(value.toLocal());

  /// `18 nov. 2026 à 15:03`, in the phone's time zone.
  static String dateTime(DateTime value) => _dateTime.format(value.toLocal());

  /// `mercredi 18 novembre`.
  static String dayHeader(DateTime value) {
    final text = _dayHeader.format(value.toLocal());
    return text.isEmpty ? text : '${text[0].toUpperCase()}${text.substring(1)}';
  }

  /// `18 nov.`, in the phone's time zone.
  static String dayMonth(DateTime value) => _dayMonth.format(value.toLocal());

  /// `15:03`.
  static String time(DateTime value) => _time.format(value.toLocal());

  /// `28:04` (minutes:seconds), never negative.
  static String countdown(Duration value) {
    final d = value.isNegative ? Duration.zero : value;
    final minutes = d.inMinutes.toString().padLeft(2, '0');
    final seconds = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  /// `10 %`, `7,5 %`.
  static String percent(num value) {
    final text = value == value.roundToDouble()
        ? value.round().toString()
        : value.toString().replaceAll('.', ',');
    return '$text\u00A0%';
  }

  /// `Novembre 2026`.
  static String month(DateTime value) {
    final text = _month.format(value);
    return text.isEmpty ? text : '${text[0].toUpperCase()}${text.substring(1)}';
  }

  /// `2026-11`: a month for the API.
  static String apiMonth(DateTime value) => _apiMonth.format(value);

  /// `2026-11-18`: a `DateOnly` for the API.
  static String apiDate(DateTime value) => _apiDate.format(value);
}
