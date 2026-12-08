/// Calendar date helpers.
///
/// These methods operate on calendar components. They do not assume that
/// every month has 30 days or that a calendar month equals 30 * 24 hours.
abstract final class AppDateUtils {
  static DateTime dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  static DateTime utcDateOnly(DateTime date) {
    return DateTime.utc(date.year, date.month, date.day);
  }

  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  static bool isBeforeDay(DateTime a, DateTime b) {
    return dateOnly(a).isBefore(dateOnly(b));
  }

  static bool isAfterDay(DateTime a, DateTime b) {
    return dateOnly(a).isAfter(dateOnly(b));
  }

  static DateTime startOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  /// Exclusive upper boundary of a calendar day.
  ///
  /// Prefer this boundary in database queries:
  /// `timestamp >= start && timestamp < nextDay`.
  static DateTime startOfNextDay(DateTime date) {
    return DateTime(date.year, date.month, date.day + 1);
  }

  static DateTime endOfDay(DateTime date) {
    return startOfNextDay(date).subtract(const Duration(microseconds: 1));
  }

  static DateTime startOfMonth(DateTime date) {
    return DateTime(date.year, date.month);
  }

  /// Exclusive upper boundary of a calendar month.
  static DateTime startOfNextMonth(DateTime date) {
    return DateTime(date.year, date.month + 1);
  }

  static DateTime endOfMonth(DateTime date) {
    return startOfNextMonth(date).subtract(const Duration(microseconds: 1));
  }

  static int daysInMonth(int year, int month) {
    if (month < 1 || month > 12) {
      throw RangeError.range(month, 1, 12, 'month');
    }

    return DateTime(year, month + 1, 0).day;
  }

  /// Adds calendar months and clamps the day to the target month's length.
  static DateTime addCalendarMonths(DateTime date, int months) {
    final absoluteMonth = date.year * 12 + (date.month - 1) + months;
    final targetYear = absoluteMonth ~/ 12;
    final targetMonth = absoluteMonth % 12 + 1;
    final lastDay = daysInMonth(targetYear, targetMonth);
    final targetDay = date.day > lastDay ? lastDay : date.day;

    return DateTime(
      targetYear,
      targetMonth,
      targetDay,
      date.hour,
      date.minute,
      date.second,
      date.millisecond,
      date.microsecond,
    );
  }

  static DateTime addCalendarDays(DateTime date, int days) {
    return DateTime(
      date.year,
      date.month,
      date.day + days,
      date.hour,
      date.minute,
      date.second,
      date.millisecond,
      date.microsecond,
    );
  }

  static int compareDays(DateTime a, DateTime b) {
    final first = DateTime.utc(a.year, a.month, a.day);
    final second = DateTime.utc(b.year, b.month, b.day);
    return first.compareTo(second);
  }

  static int calendarMonthDifference(DateTime from, DateTime to) {
    return (to.year - from.year) * 12 + to.month - from.month;
  }

  static bool isLeapYear(int year) {
    return year % 400 == 0 || (year % 4 == 0 && year % 100 != 0);
  }
}

/// Inclusive calendar date range.
///
/// The start and end are normalized to date-only values.
class DateRange {
  DateRange({required DateTime start, required DateTime end})
    : start = AppDateUtils.dateOnly(start),
      end = AppDateUtils.dateOnly(end) {
    if (this.end.isBefore(this.start)) {
      throw ArgumentError('Date range end cannot be before start.');
    }
  }

  final DateTime start;
  final DateTime end;

  bool contains(DateTime date) {
    final normalized = AppDateUtils.dateOnly(date);
    return !normalized.isBefore(start) && !normalized.isAfter(end);
  }

  int get calendarDays => end.difference(start).inDays + 1;

  bool overlaps(DateRange other) {
    return !end.isBefore(other.start) && !start.isAfter(other.end);
  }
}
