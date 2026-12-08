/// Date-time helpers for parsing, comparison and timestamp conversion.
abstract final class DateTimeUtils {
  static DateTime? tryParseIso8601(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }

    return DateTime.tryParse(value.trim());
  }

  static DateTime parseIso8601(String value) {
    final parsed = tryParseIso8601(value);

    if (parsed == null) {
      throw FormatException('Invalid ISO-8601 date-time: $value');
    }

    return parsed;
  }

  static DateTime toUtc(DateTime value) => value.toUtc();

  static DateTime toLocal(DateTime value) => value.toLocal();

  static int toUnixMilliseconds(DateTime value) {
    return value.toUtc().millisecondsSinceEpoch;
  }

  static int toUnixSeconds(DateTime value) {
    return value.toUtc().millisecondsSinceEpoch ~/ 1000;
  }

  static DateTime fromUnixMilliseconds(int value) {
    return DateTime.fromMillisecondsSinceEpoch(value, isUtc: true);
  }

  static DateTime fromUnixSeconds(int value) {
    return DateTime.fromMillisecondsSinceEpoch(value * 1000, isUtc: true);
  }

  static bool isSameInstant(DateTime a, DateTime b) {
    return a.toUtc().isAtSameMomentAs(b.toUtc());
  }

  static bool isWithin({
    required DateTime value,
    required DateTime start,
    required DateTime end,
    bool includeStart = true,
    bool includeEnd = true,
  }) {
    final instant = value.toUtc();
    final lower = start.toUtc();
    final upper = end.toUtc();

    if (upper.isBefore(lower)) {
      throw ArgumentError('End date-time cannot be before start.');
    }

    final afterStart = includeStart
        ? !instant.isBefore(lower)
        : instant.isAfter(lower);

    final beforeEnd = includeEnd
        ? !instant.isAfter(upper)
        : instant.isBefore(upper);

    return afterStart && beforeEnd;
  }

  static Duration difference(DateTime start, DateTime end) {
    return end.toUtc().difference(start.toUtc());
  }

  static bool isExpired(DateTime expiry, {DateTime? now}) {
    final reference = (now ?? DateTime.now()).toUtc();
    return !expiry.toUtc().isAfter(reference);
  }

  static String toIso8601Utc(DateTime value) {
    return value.toUtc().toIso8601String();
  }
}
