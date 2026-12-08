import 'package:decimal/decimal.dart';

import 'decimal_utils.dart';

/// Input validation helpers used across WAKALA SMART.
abstract final class AppValidators {
  static String? required(String? value, {String fieldName = 'Field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required.';
    }

    return null;
  }

  static String? minLength(
    String? value, {
    required int length,
    String fieldName = 'Value',
  }) {
    if (length < 0) {
      throw RangeError.value(length, 'length');
    }

    if (value == null || value.trim().length < length) {
      return '$fieldName must contain at least $length characters.';
    }

    return null;
  }

  static String? maxLength(
    String? value, {
    required int length,
    String fieldName = 'Value',
  }) {
    if (length < 0) {
      throw RangeError.value(length, 'length');
    }

    if (value != null && value.trim().length > length) {
      return '$fieldName cannot exceed $length characters.';
    }

    return null;
  }

  static bool isValidEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return false;
    }

    final email = value.trim();

    if (email.length > 254) {
      return false;
    }

    return RegExp(
      r"^[A-Za-z0-9.!#$%&'*+/=?^_`{|}~-]+@"
      r'[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?'
      r'(?:\.[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?)+$',
    ).hasMatch(email);
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email address is required.';
    }

    if (!isValidEmail(value)) {
      return 'Enter a valid email address.';
    }

    return null;
  }

  /// Accepts Tanzanian mobile numbers in forms such as:
  /// 0712345678, 255712345678, +255712345678.
  static String? normalizeTanzanianMobile(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }

    var phone = value.trim().replaceAll(RegExp(r'[\s().-]'), '');

    if (phone.startsWith('+')) {
      phone = phone.substring(1);
    }

    if (phone.startsWith('0')) {
      phone = '255${phone.substring(1)}';
    }

    if (!RegExp(r'^255[67][0-9]{8}$').hasMatch(phone)) {
      return null;
    }

    return phone;
  }

  static bool isValidTanzanianMobile(String? value) {
    return normalizeTanzanianMobile(value) != null;
  }

  static String? tanzanianMobile(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Mobile number is required.';
    }

    if (!isValidTanzanianMobile(value)) {
      return 'Enter a valid Tanzanian mobile number.';
    }

    return null;
  }

  static bool isValidDecimal(String? value) {
    return DecimalUtils.tryParse(value) != null;
  }

  static String? decimal(String? value, {String fieldName = 'Value'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required.';
    }

    if (!isValidDecimal(value)) {
      return '$fieldName must be a valid decimal number.';
    }

    return null;
  }

  static String? positiveAmount(String? value, {String fieldName = 'Amount'}) {
    final basicError = decimal(value, fieldName: fieldName);

    if (basicError != null) {
      return basicError;
    }

    final amount = DecimalUtils.parse(value!);

    if (amount <= Decimal.zero) {
      return '$fieldName must be greater than zero.';
    }

    return null;
  }

  static String? nonNegativeAmount(
    String? value, {
    String fieldName = 'Amount',
  }) {
    final basicError = decimal(value, fieldName: fieldName);

    if (basicError != null) {
      return basicError;
    }

    final amount = DecimalUtils.parse(value!);

    if (amount < Decimal.zero) {
      return '$fieldName cannot be negative.';
    }

    return null;
  }

  static String? amountWithinRange(
    String? value, {
    required Decimal minimum,
    required Decimal maximum,
    String fieldName = 'Amount',
  }) {
    if (maximum < minimum) {
      throw ArgumentError('Maximum cannot be less than minimum.');
    }

    final basicError = decimal(value, fieldName: fieldName);

    if (basicError != null) {
      return basicError;
    }

    final amount = DecimalUtils.parse(value!);

    if (amount < minimum || amount > maximum) {
      return '$fieldName must be between $minimum and $maximum.';
    }

    return null;
  }

  static bool isValidPassword(String? value, {int minLength = 8}) {
    if (value == null || value.length < minLength) {
      return false;
    }

    return true;
  }

  static String? password(
    String? value, {
    int minLength = 8,
    int maxLength = 128,
  }) {
    if (minLength < 1 || maxLength < minLength) {
      throw ArgumentError('Invalid password length limits.');
    }

    if (value == null || value.isEmpty) {
      return 'Password is required.';
    }

    if (value.length < minLength) {
      return 'Password must contain at least $minLength characters.';
    }

    if (value.length > maxLength) {
      return 'Password cannot exceed $maxLength characters.';
    }

    return null;
  }

  static String? confirmPassword({
    required String? password,
    required String? confirmation,
  }) {
    if (confirmation == null || confirmation.isEmpty) {
      return 'Please confirm your password.';
    }

    if (password != confirmation) {
      return 'Passwords do not match.';
    }

    return null;
  }

  static String? percentage(String? value, {String fieldName = 'Percentage'}) {
    final basicError = decimal(value, fieldName: fieldName);

    if (basicError != null) {
      return basicError;
    }

    final amount = DecimalUtils.parse(value!);

    if (amount < Decimal.zero || amount > Decimal.fromInt(100)) {
      return '$fieldName must be between 0 and 100.';
    }

    return null;
  }

  static String? username(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Username is required.';
    }

    final normalized = value.trim();

    if (normalized.length < 3 || normalized.length > 30) {
      return 'Username must contain 3 to 30 characters.';
    }

    if (!RegExp(r'^[A-Za-z0-9_.-]+$').hasMatch(normalized)) {
      return 'Username contains unsupported characters.';
    }

    return null;
  }
}
