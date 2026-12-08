/// Time-zone helpers for Africa/Dar_es_Salaam.
///
/// Dar es Salaam uses UTC+03:00 and does not observe daylight saving time.
///
/// Dart's DateTime does not retain an arbitrary IANA timezone. Therefore,
/// [DarEsSalaamWallTime] explicitly represents local wall-clock components.
abstract final class TimezoneUtils {
  static const String darEsSalaamZoneId = 'Africa/Dar_es_Salaam';
  static const Duration darEsSalaamUtcOffset = Duration(hours: 3);

  /// Converts an absolute instant to Dar es Salaam wall-clock components.
  static DarEsSalaamWallTime fromUtc(DateTime instant) {
    final localComponents = instant.toUtc().add(darEsSalaamUtcOffset);
    return DarEsSalaamWallTime.fromDateTime(localComponents);
  }

  /// Converts Dar es Salaam wall-clock components to a UTC instant.
  static DateTime toUtc(DarEsSalaamWallTime wallTime) {
    return DateTime.utc(
      wallTime.year,
      wallTime.month,
      wallTime.day,
      wallTime.hour,
      wallTime.minute,
      wallTime.second,
      wallTime.millisecond,
      wallTime.microsecond,
    ).subtract(darEsSalaamUtcOffset);
  }

  /// Converts a UTC instant to a DateTime whose UTC fields represent
  /// Dar es Salaam wall-clock time.
  ///
  /// This is useful for display/calendar component calculations only.
  /// Do not treat the returned value as the original UTC instant.
  static DateTime toWallClockDateTime(DateTime instant) {
    final wallTime = fromUtc(instant);
    return DateTime.utc(
      wallTime.year,
      wallTime.month,
      wallTime.day,
      wallTime.hour,
      wallTime.minute,
      wallTime.second,
      wallTime.millisecond,
      wallTime.microsecond,
    );
  }

  static DateTime nowUtc() => DateTime.now().toUtc();

  static DarEsSalaamWallTime nowInDarEsSalaam() {
    return fromUtc(nowUtc());
  }

  static String formatOffset() => '+03:00';
}

/// Immutable Dar es Salaam local wall-clock representation.
class DarEsSalaamWallTime implements Comparable<DarEsSalaamWallTime> {
  DarEsSalaamWallTime({
    required this.year,
    required this.month,
    required this.day,
    this.hour = 0,
    this.minute = 0,
    this.second = 0,
    this.millisecond = 0,
    this.microsecond = 0,
  }) {
    // DateTime validates calendar components and normalizes overflow.
    // Compare the normalized components to reject invalid input.
    final normalized = DateTime.utc(
      year,
      month,
      day,
      hour,
      minute,
      second,
      millisecond,
      microsecond,
    );

    if (normalized.year != year ||
        normalized.month != month ||
        normalized.day != day ||
        normalized.hour != hour ||
        normalized.minute != minute ||
        normalized.second != second ||
        normalized.millisecond != millisecond ||
        normalized.microsecond != microsecond) {
      throw ArgumentError('Invalid Dar es Salaam date-time components.');
    }
  }

  factory DarEsSalaamWallTime.fromDateTime(DateTime value) {
    return DarEsSalaamWallTime(
      year: value.year,
      month: value.month,
      day: value.day,
      hour: value.hour,
      minute: value.minute,
      second: value.second,
      millisecond: value.millisecond,
      microsecond: value.microsecond,
    );
  }

  final int year;
  final int month;
  final int day;
  final int hour;
  final int minute;
  final int second;
  final int millisecond;
  final int microsecond;

  @override
  int compareTo(DarEsSalaamWallTime other) {
    return toComparableUtc().compareTo(other.toComparableUtc());
  }

  DateTime toComparableUtc() {
    return DateTime.utc(
      year,
      month,
      day,
      hour,
      minute,
      second,
      millisecond,
      microsecond,
    );
  }

  @override
  String toString() {
    final date =
        '${year.toString().padLeft(4, '0')}-'
        '${month.toString().padLeft(2, '0')}-'
        '${day.toString().padLeft(2, '0')}';

    final time =
        '${hour.toString().padLeft(2, '0')}:'
        '${minute.toString().padLeft(2, '0')}:'
        '${second.toString().padLeft(2, '0')}';

    return '$date'
        'T'
        '$time+03:00';
  }
}
