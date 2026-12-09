import 'package:equatable/equatable.dart';

import '../../../../core/entities/money.dart';
import 'holding.dart';

/// A [Holding] valued at the current market price.
///
/// Everything on the holdings screen is derived from these two numbers, so a
/// row and the aggregate summary can never disagree.
class Position extends Equatable {
  /// Creates a position.
  const Position({required this.holding, required this.lastTradedPrice});

  /// The shares held.
  final Holding holding;

  /// Price used to value them.
  final Money lastTradedPrice;

  /// Symbol of the holding.
  String get symbol => holding.symbol;

  /// Shares held.
  int get quantity => holding.quantity;

  /// Total amount spent on the shares held.
  Money get investedValue => holding.investedValue;

  /// Average cost per share.
  Money get averageCost => holding.averageCost;

  /// What the shares are worth at [lastTradedPrice].
  Money get currentValue => lastTradedPrice.times(holding.quantity);

  /// Profit or loss against what was paid.
  Money get profitLoss => currentValue - investedValue;

  /// Profit or loss as basis points of the amount invested.
  int get profitLossBasisPoints => profitLoss.percentOfBasisPoints(investedValue);

  @override
  List<Object?> get props => <Object?>[holding, lastTradedPrice];
}
