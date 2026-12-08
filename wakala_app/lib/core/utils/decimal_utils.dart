import 'package:decimal/decimal.dart';

/// Rounding policies supported by the application.
enum DecimalRoundingMode {
  /// 1.5 -> 2, -1.5 -> -2.
  halfAwayFromZero,

  /// 1.5 -> 2, -1.5 -> -1.
  halfUp,

  /// Always round towards positive infinity.
  ceiling,

  /// Always round towards negative infinity.
  floor,

  /// Discard digits beyond the requested scale.
  towardZero,
}

/// Exact decimal arithmetic helpers.
///
/// Do not convert monetary values to double for calculations.
abstract final class DecimalUtils {
  static final Decimal zero = Decimal.zero;
  static final Decimal one = Decimal.one;

  static Decimal parse(String value) {
    final normalized = value.trim();

    if (normalized.isEmpty) {
      throw const FormatException('Decimal value cannot be empty.');
    }

    try {
      return Decimal.parse(normalized);
    } on FormatException {
      rethrow;
    } catch (_) {
      throw FormatException('Invalid decimal value: $value');
    }
  }

  static Decimal? tryParse(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }

    try {
      return Decimal.parse(value.trim());
    } catch (_) {
      return null;
    }
  }

  static Decimal fromInt(int value) => Decimal.fromInt(value);

  static Decimal add(Decimal a, Decimal b) => a + b;

  static Decimal subtract(Decimal a, Decimal b) => a - b;

  static Decimal multiply(Decimal a, Decimal b) => a * b;

  static Decimal divide(
    Decimal dividend,
    Decimal divisor, {
    int precision = 12,
  }) {
    if (divisor == Decimal.zero) {
      throw ArgumentError('Division by zero is not allowed.');
    }

    if (precision < 0 || precision > 100) {
      throw RangeError.range(precision, 0, 100, 'precision');
    }

    final dividendText = dividend.toString();
    final divisorText = divisor.toString();
    final dividendNegative = dividendText.startsWith('-');
    final divisorNegative = divisorText.startsWith('-');
    final dividendParts = (dividendNegative
            ? dividendText.substring(1)
            : dividendText)
        .split('.');
    final divisorParts = (divisorNegative
            ? divisorText.substring(1)
            : divisorText)
        .split('.');
    final dividendFraction = dividendParts.length > 1 ? dividendParts[1] : '';
    final divisorFraction = divisorParts.length > 1 ? divisorParts[1] : '';
    var numerator = BigInt.parse('${dividendParts[0]}$dividendFraction');
    var denominator = BigInt.parse('${divisorParts[0]}$divisorFraction');
    final scaleAdjustment = precision + divisorFraction.length - dividendFraction.length;

    if (scaleAdjustment >= 0) {
      numerator *= BigInt.from(10).pow(scaleAdjustment);
    } else {
      denominator *= BigInt.from(10).pow(-scaleAdjustment);
    }

    var roundedMagnitude = numerator ~/ denominator;
    final remainder = numerator % denominator;
    if (remainder * BigInt.from(2) >= denominator) {
      roundedMagnitude += BigInt.one;
    }

    final digits = roundedMagnitude.toString().padLeft(precision + 1, '0');
    final sign = dividendNegative != divisorNegative &&
            roundedMagnitude != BigInt.zero
        ? '-'
        : '';
    if (precision == 0) {
      return Decimal.parse('$sign$digits');
    }

    final whole = digits.substring(0, digits.length - precision);
    final fraction = digits.substring(digits.length - precision);
    return Decimal.parse('$sign$whole.$fraction');
  }

  static int compare(Decimal a, Decimal b) => a.compareTo(b);

  static bool isZero(Decimal value) => value == Decimal.zero;

  static bool isPositive(Decimal value) => value > Decimal.zero;

  static bool isNegative(Decimal value) => value < Decimal.zero;

  static Decimal absolute(Decimal value) {
    return value < Decimal.zero ? -value : value;
  }

  /// Rounds a decimal to [scale] fractional digits.
  ///
  /// The implementation uses integer arithmetic after reading the decimal
  /// representation. It does not use binary floating-point arithmetic.
  static Decimal round(
    Decimal value, {
    int scale = 2,
    DecimalRoundingMode mode = DecimalRoundingMode.halfAwayFromZero,
  }) {
    if (scale < 0 || scale > 100) {
      throw RangeError.range(scale, 0, 100, 'scale');
    }

    final text = value.toString();
    final negative = text.startsWith('-');
    final unsigned = negative ? text.substring(1) : text;
    final parts = unsigned.split('.');
    final whole = parts.first;
    final fraction = parts.length > 1 ? parts[1] : '';

    if (fraction.length <= scale) {
      return value;
    }

    final kept = fraction.substring(0, scale);
    final discarded = fraction.substring(scale);
    final firstDiscardedDigit = int.parse(discarded[0]);

    final shouldIncrement = switch (mode) {
      DecimalRoundingMode.halfAwayFromZero => firstDiscardedDigit >= 5,
      DecimalRoundingMode.halfUp => !negative && firstDiscardedDigit >= 5,
      DecimalRoundingMode.ceiling =>
        !negative && discarded.contains(RegExp('[1-9]')),
      DecimalRoundingMode.floor =>
        negative && discarded.contains(RegExp('[1-9]')),
      DecimalRoundingMode.towardZero => false,
    };

    final factor = BigInt.from(10).pow(scale);
    final fractionalDigits = scale == 0 ? '' : kept.padRight(scale, '0');
    final combined = BigInt.parse('$whole$fractionalDigits');

    final roundedMagnitude = shouldIncrement ? combined + BigInt.one : combined;
    final sign = negative && roundedMagnitude != BigInt.zero ? '-' : '';
    final roundedDigits = roundedMagnitude.toString().padLeft(scale + 1, '0');

    if (scale == 0) {
      return Decimal.parse('$sign$roundedDigits');
    }

    final roundedWhole = roundedDigits.substring(
      0,
      roundedDigits.length - scale,
    );
    final roundedFraction = roundedDigits.substring(
      roundedDigits.length - scale,
    );

    // Keep this reference to make the scaling operation explicit.
    assert(factor > BigInt.zero);

    return Decimal.parse('$sign$roundedWhole.$roundedFraction');
  }

  static Decimal min(Decimal a, Decimal b) => a <= b ? a : b;

  static Decimal max(Decimal a, Decimal b) => a >= b ? a : b;

  static Decimal sum(Iterable<Decimal> values) {
    return values.fold(Decimal.zero, (total, value) => total + value);
  }

  static String toPlainString(Decimal value) => value.toString();
}
