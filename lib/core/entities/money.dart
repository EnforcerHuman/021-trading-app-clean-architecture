import 'package:equatable/equatable.dart';

/// An amount of money held as a whole number of paise (1 INR = 100 paise).
///
/// Every price, balance, order value and P&L figure in the app is a [Money].
/// Integer arithmetic is used throughout, so repeated buys, sells and live
/// price updates never drift the way `double` maths would.
class Money extends Equatable {
  /// Creates an amount from [paise].
  const Money.fromPaise(this.paise);

  /// Zero rupees.
  const Money.zero() : paise = 0;

  /// The amount in paise. Negative values are allowed and mean a loss.
  final int paise;

  /// Whether this amount is exactly zero.
  bool get isZero => paise == 0;

  /// Whether this amount is below zero.
  bool get isNegative => paise < 0;

  /// Whether this amount is above zero.
  bool get isPositive => paise > 0;

  /// Sum of this amount and [other].
  Money operator +(Money other) => Money.fromPaise(paise + other.paise);

  /// Difference between this amount and [other].
  Money operator -(Money other) => Money.fromPaise(paise - other.paise);

  /// The negated amount.
  Money operator -() => Money.fromPaise(-paise);

  /// This amount repeated [quantity] times, used for order value and market value.
  Money times(int quantity) => Money.fromPaise(paise * quantity);

  /// Whether this amount is larger than [other].
  bool isGreaterThan(Money other) => paise > other.paise;

  /// Whether this amount is smaller than [other].
  bool isLessThan(Money other) => paise < other.paise;

  /// Whether this amount is at least [other].
  bool isAtLeast(Money other) => paise >= other.paise;

  /// This amount as a share of [base] in basis points (10000 basis points = 100%).
  ///
  /// Used for change % and P&L %; returns 0 when [base] is zero.
  int percentOfBasisPoints(Money base) =>
      base.paise == 0 ? 0 : divideRounded(paise * 10000, base.paise);

  /// Integer division rounded half away from zero.
  static int divideRounded(int numerator, int denominator) {
    if (denominator == 0) return 0;
    final isNegative = (numerator < 0) != (denominator < 0);
    final absNumerator = numerator.abs();
    final absDenominator = denominator.abs();
    final rounded = (absNumerator * 2 + absDenominator) ~/ (absDenominator * 2);
    return isNegative ? -rounded : rounded;
  }

  /// Formats the amount as `₹1,23,456.78` using Indian digit grouping.
  ///
  /// Set [withSign] to prefix positive amounts with `+`, which is how gains
  /// are shown next to losses.
  String format({bool withSign = false}) {
    final absolute = paise.abs();
    final rupees = _groupIndian((absolute ~/ 100).toString());
    final fraction = (absolute % 100).toString().padLeft(2, '0');
    final sign = paise < 0 ? '-' : (withSign && paise > 0 ? '+' : '');
    return '$sign₹$rupees.$fraction';
  }

  /// Formats basis points as `+12.34%`.
  static String formatBasisPoints(int basisPoints, {bool withSign = true}) {
    final sign = basisPoints < 0 ? '-' : (withSign && basisPoints > 0 ? '+' : '');
    final absolute = basisPoints.abs();
    final fraction = (absolute % 100).toString().padLeft(2, '0');
    return '$sign${absolute ~/ 100}.$fraction%';
  }

  /// Parses rupee input such as `1234.5` into [Money], or null when invalid.
  static Money? tryParseRupees(String input) {
    final match = RegExp(r'^(\d+)(?:\.(\d{1,2}))?$').firstMatch(input.trim());
    if (match == null) return null;
    final rupees = int.parse(match.group(1)!);
    final paise = int.parse((match.group(2) ?? '').padRight(2, '0'));
    return Money.fromPaise(rupees * 100 + paise);
  }

  /// Groups digits the Indian way: the last three digits, then pairs.
  static String _groupIndian(String digits) {
    if (digits.length <= 3) return digits;
    final lastThree = digits.substring(digits.length - 3);
    var rest = digits.substring(0, digits.length - 3);
    final groups = <String>[];
    while (rest.length > 2) {
      groups.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) groups.insert(0, rest);
    return '${groups.join(',')},$lastThree';
  }

  @override
  List<Object?> get props => <Object?>[paise];
}
