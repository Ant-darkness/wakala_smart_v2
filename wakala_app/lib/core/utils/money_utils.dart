import 'package:decimal/decimal.dart';

import 'decimal_utils.dart';

/// Monetary value with an explicit currency and decimal scale.
class Money {
  Money({required this.amount, required String currencyCode, this.scale = 2})
    : currencyCode = currencyCode.trim().toUpperCase() {
    if (!RegExp(r'^[A-Z]{3}$').hasMatch(this.currencyCode)) {
      throw ArgumentError.value(currencyCode, 'currencyCode');
    }

    if (scale < 0 || scale > 6) {
      throw RangeError.range(scale, 0, 6, 'scale');
    }
  }

  final Decimal amount;
  final String currencyCode;
  final int scale;

  Money add(Money other) {
    _ensureCompatible(other);
    return Money(
      amount: DecimalUtils.round(amount + other.amount, scale: scale),
      currencyCode: currencyCode,
      scale: scale,
    );
  }

  Money subtract(Money other) {
    _ensureCompatible(other);
    return Money(
      amount: DecimalUtils.round(amount - other.amount, scale: scale),
      currencyCode: currencyCode,
      scale: scale,
    );
  }

  Money multiply(Decimal multiplier) {
    return Money(
      amount: DecimalUtils.round(amount * multiplier, scale: scale),
      currencyCode: currencyCode,
      scale: scale,
    );
  }

  Money abs() {
    return Money(
      amount: DecimalUtils.absolute(amount),
      currencyCode: currencyCode,
      scale: scale,
    );
  }

  bool get isZero => amount == Decimal.zero;

  bool get isNegative => amount < Decimal.zero;

  bool get isPositive => amount > Decimal.zero;

  void _ensureCompatible(Money other) {
    if (currencyCode != other.currencyCode) {
      throw ArgumentError(
        'Cannot combine $currencyCode with ${other.currencyCode}.',
      );
    }

    if (scale != other.scale) {
      throw ArgumentError('Cannot combine Money values with different scales.');
    }
  }

  @override
  String toString() => '$amount $currencyCode';

  @override
  bool operator ==(Object other) {
    return other is Money &&
        other.amount == amount &&
        other.currencyCode == currencyCode &&
        other.scale == scale;
  }

  @override
  int get hashCode => Object.hash(amount, currencyCode, scale);
}

/// Helpers for common monetary calculations.
abstract final class MoneyUtils {
  static Money zero({required String currencyCode, int scale = 2}) {
    return Money(
      amount: Decimal.zero,
      currencyCode: currencyCode,
      scale: scale,
    );
  }

  static Money sum(
    Iterable<Money> values, {
    required String currencyCode,
    int scale = 2,
  }) {
    var total = Decimal.zero;

    for (final value in values) {
      if (value.currencyCode != currencyCode.toUpperCase() ||
          value.scale != scale) {
        throw ArgumentError(
          'All monetary values must use the same currency and scale.',
        );
      }

      total += value.amount;
    }

    return Money(
      amount: DecimalUtils.round(total, scale: scale),
      currencyCode: currencyCode,
      scale: scale,
    );
  }

  /// Calculates a percentage of [amount].
  ///
  /// Example: percentageOf(100000, 10) returns 10000.
  static Decimal percentageOf({
    required Decimal amount,
    required Decimal percentage,
    int scale = 2,
  }) {
    if (percentage < Decimal.zero) {
      throw ArgumentError('Percentage cannot be negative.');
    }

    final result = amount * percentage / Decimal.fromInt(100);
    return DecimalUtils.round(
      result.toDecimal(scaleOnInfinitePrecision: scale + 10),
      scale: scale,
    );
  }

  /// Calculates a percentage amount and adds it to the base amount.
  static Decimal addPercentage({
    required Decimal amount,
    required Decimal percentage,
    int scale = 2,
  }) {
    final extra = percentageOf(
      amount: amount,
      percentage: percentage,
      scale: scale,
    );

    return DecimalUtils.round(amount + extra, scale: scale);
  }

  /// Calculates a percentage discount and subtracts it from the base.
  static Decimal subtractPercentage({
    required Decimal amount,
    required Decimal percentage,
    int scale = 2,
  }) {
    if (percentage < Decimal.zero || percentage > Decimal.fromInt(100)) {
      throw ArgumentError('Discount percentage must be between 0 and 100.');
    }

    final discount = percentageOf(
      amount: amount,
      percentage: percentage,
      scale: scale,
    );

    return DecimalUtils.round(amount - discount, scale: scale);
  }

  /// Calculates the remaining balance.
  ///
  /// A negative result is preserved because it may indicate overpayment.
  static Decimal remaining({
    required Decimal total,
    required Decimal paid,
    int scale = 2,
  }) {
    return DecimalUtils.round(total - paid, scale: scale);
  }

  /// Calculates the non-negative outstanding balance.
  static Decimal outstanding({
    required Decimal total,
    required Decimal paid,
    int scale = 2,
  }) {
    final balance = total - paid;
    return DecimalUtils.round(
      balance < Decimal.zero ? Decimal.zero : balance,
      scale: scale,
    );
  }
}
