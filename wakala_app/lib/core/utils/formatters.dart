import 'package:decimal/decimal.dart';
import 'package:intl/intl.dart';

/// Presentation formatters for dates, numbers, currency and phone numbers.
abstract final class AppFormatters {
  static const String defaultLocale = 'sw_TZ';
  static const String defaultCurrency = 'TZS';

  static String decimal(
    Decimal value, {
    String locale = defaultLocale,
    int? decimalDigits,
  }) {
    final formatter = NumberFormat.decimalPattern(locale);

    if (decimalDigits != null) {
      if (decimalDigits < 0 || decimalDigits > 12) {
        throw RangeError.range(decimalDigits, 0, 12, 'decimalDigits');
      }

      formatter.minimumFractionDigits = decimalDigits;
      formatter.maximumFractionDigits = decimalDigits;
    }

    return formatter.format(value.toDouble());
  }

  static String integer(int value, {String locale = defaultLocale}) {
    return NumberFormat.decimalPattern(locale).format(value);
  }

  static String currency(
    Decimal amount, {
    String currencyCode = defaultCurrency,
    String locale = defaultLocale,
    int decimalDigits = 2,
    bool name = false,
  }) {
    if (decimalDigits < 0 || decimalDigits > 6) {
      throw RangeError.range(decimalDigits, 0, 6, 'decimalDigits');
    }

    final formatter = NumberFormat.currency(
      locale: locale,
      name: name ? currencyCode : null,
      symbol: name ? '' : _currencySymbol(currencyCode),
      decimalDigits: decimalDigits,
    );

    return formatter.format(amount.toDouble()).trim();
  }

  static String date(
    DateTime value, {
    String locale = defaultLocale,
    String pattern = 'dd/MM/yyyy',
  }) {
    return DateFormat(pattern, locale).format(value);
  }

  static String dateTime(
    DateTime value, {
    String locale = defaultLocale,
    String pattern = 'dd/MM/yyyy HH:mm',
  }) {
    return DateFormat(pattern, locale).format(value);
  }

  static String time(
    DateTime value, {
    String locale = defaultLocale,
    bool use24HourFormat = true,
  }) {
    final pattern = use24HourFormat ? 'HH:mm' : 'h:mm a';
    return DateFormat(pattern, locale).format(value);
  }

  static String monthYear(DateTime value, {String locale = defaultLocale}) {
    return DateFormat('MMMM yyyy', locale).format(value);
  }

  static String relativeCalendarDate(
    DateTime value, {
    required DateTime reference,
    String locale = defaultLocale,
  }) {
    final target = DateTime.utc(value.year, value.month, value.day);
    final today = DateTime.utc(reference.year, reference.month, reference.day);

    final difference = target.difference(today).inDays;

    if (difference == 0) {
      return locale.startsWith('sw') ? 'Leo' : 'Today';
    }

    if (difference == -1) {
      return locale.startsWith('sw') ? 'Jana' : 'Yesterday';
    }

    if (difference == 1) {
      return locale.startsWith('sw') ? 'Kesho' : 'Tomorrow';
    }

    return date(value, locale: locale);
  }

  /// Removes common phone-number separators without changing the number.
  static String cleanPhoneNumber(String value) {
    return value.replaceAll(RegExp(r'[\s().-]'), '');
  }

  static String maskPhoneNumber(
    String value, {
    int visibleLastDigits = 4,
    String maskCharacter = '*',
  }) {
    if (visibleLastDigits < 0) {
      throw RangeError.value(visibleLastDigits, 'visibleLastDigits');
    }

    if (maskCharacter.length != 1) {
      throw ArgumentError('Mask character must be exactly one character.');
    }

    final cleaned = cleanPhoneNumber(value);

    if (cleaned.length <= visibleLastDigits) {
      return cleaned;
    }

    final hiddenLength = cleaned.length - visibleLastDigits;
    return maskCharacter * hiddenLength + cleaned.substring(hiddenLength);
  }

  static String _currencySymbol(String currencyCode) {
    return switch (currencyCode.toUpperCase()) {
      'TZS' => 'TZS',
      'KES' => 'KES',
      'UGX' => 'UGX',
      'USD' => r'$',
      'EUR' => '€',
      'GBP' => '£',
      _ => currencyCode.toUpperCase(),
    };
  }
}
