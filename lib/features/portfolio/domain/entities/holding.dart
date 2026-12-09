import 'package:equatable/equatable.dart';

import '../../../../core/entities/money.dart';

/// A position the portfolio owns: how much of a symbol is held and what it cost.
///
/// Cost is kept as the total invested amount rather than an average price, so
/// repeated buys add up exactly and no rounding error creeps into the book
/// value. The average price is derived for display.
class Holding extends Equatable {
  /// Creates a holding.
  const Holding({
    required this.symbol,
    required this.quantity,
    required this.investedValue,
  });

  /// Symbol being held.
  final String symbol;

  /// Shares held.
  final int quantity;

  /// Total amount spent on the shares still held.
  final Money investedValue;

  /// Average cost per share, rounded to the nearest paisa.
  Money get averageCost =>
      Money.fromPaise(Money.divideRounded(investedValue.paise, quantity));

  /// A copy after buying [quantity] more shares for [value].
  Holding withPurchase({required int quantity, required Money value}) => Holding(
        symbol: symbol,
        quantity: this.quantity + quantity,
        investedValue: investedValue + value,
      );

  /// A copy after selling [quantity] shares.
  ///
  /// The cost basis is reduced in proportion to the shares sold, so the average
  /// cost of what is left stays the same. Selling everything returns a holding
  /// with no shares and no cost, which the repository drops.
  Holding withSale({required int quantity}) {
    final remaining = this.quantity - quantity;
    if (remaining <= 0) {
      return Holding(symbol: symbol, quantity: 0, investedValue: const Money.zero());
    }
    final remainingValue = Money.fromPaise(
      Money.divideRounded(investedValue.paise * remaining, this.quantity),
    );
    return Holding(symbol: symbol, quantity: remaining, investedValue: remainingValue);
  }

  @override
  List<Object?> get props => <Object?>[symbol, quantity, investedValue];
}
