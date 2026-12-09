import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/core/entities/money.dart';

void main() {
  group('Money', () {
    test('adds and subtracts in integer paise without drift', () {
      var total = const Money.zero();
      for (var i = 0; i < 1000; i++) {
        total = total + const Money.fromPaise(10);
      }
      expect(total.paise, 10000);
      expect((total - const Money.fromPaise(1)).paise, 9999);
      expect((-total).paise, -10000);
    });

    test('multiplies by quantity for order value', () {
      expect(const Money.fromPaise(1234).times(7).paise, 8638);
      expect(const Money.fromPaise(1234).times(0).isZero, isTrue);
    });

    test('formats with Indian digit grouping', () {
      expect(const Money.fromPaise(100000000).format(), '₹10,00,000.00');
      expect(const Money.fromPaise(123456789).format(), '₹12,34,567.89');
      expect(const Money.fromPaise(5).format(), '₹0.05');
      expect(const Money.fromPaise(0).format(), '₹0.00');
      expect(const Money.fromPaise(-250000).format(), '-₹2,500.00');
      expect(const Money.fromPaise(250000).format(withSign: true), '+₹2,500.00');
      expect(const Money.fromPaise(250000).format(), '₹2,500.00');
    });

    test('formats basis points as a percentage', () {
      expect(Money.formatBasisPoints(1234), '+12.34%');
      expect(Money.formatBasisPoints(-1234), '-12.34%');
      expect(Money.formatBasisPoints(0), '0.00%');
      expect(Money.formatBasisPoints(10000, withSign: false), '100.00%');
    });

    test('computes a share of a base in basis points', () {
      final change = const Money.fromPaise(500) - const Money.fromPaise(480);
      expect(change.percentOfBasisPoints(const Money.fromPaise(480)), 417);
      expect(const Money.fromPaise(10).percentOfBasisPoints(const Money.zero()), 0);
    });

    test('rounds integer division half away from zero', () {
      expect(Money.divideRounded(5, 2), 3);
      expect(Money.divideRounded(-5, 2), -3);
      expect(Money.divideRounded(5, -2), -3);
      expect(Money.divideRounded(4, 2), 2);
      expect(Money.divideRounded(1, 0), 0);
    });

    test('parses rupee input and rejects anything else', () {
      expect(Money.tryParseRupees('1234')?.paise, 123400);
      expect(Money.tryParseRupees(' 1234.5 ')?.paise, 123450);
      expect(Money.tryParseRupees('1234.56')?.paise, 123456);
      expect(Money.tryParseRupees('12.345'), isNull);
      expect(Money.tryParseRupees('abc'), isNull);
      expect(Money.tryParseRupees('-5'), isNull);
      expect(Money.tryParseRupees(''), isNull);
    });

    test('compares amounts', () {
      expect(const Money.fromPaise(2).isGreaterThan(const Money.fromPaise(1)), isTrue);
      expect(const Money.fromPaise(1).isLessThan(const Money.fromPaise(2)), isTrue);
      expect(const Money.fromPaise(2).isAtLeast(const Money.fromPaise(2)), isTrue);
      expect(const Money.fromPaise(-1).isNegative, isTrue);
      expect(const Money.fromPaise(1).isPositive, isTrue);
    });

    test('two amounts with the same paise are equal', () {
      expect(const Money.fromPaise(500), const Money.fromPaise(500));
    });
  });
}
