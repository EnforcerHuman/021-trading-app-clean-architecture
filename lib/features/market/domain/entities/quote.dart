import 'package:equatable/equatable.dart';

import '../../../../core/entities/money.dart';
import '../../../../core/entities/price_direction.dart';

/// The latest price of a stock at one instant.
class Quote extends Equatable {
  /// Creates a quote.
  const Quote({
    required this.symbol,
    required this.lastTradedPrice,
    required this.previousClose,
    required this.direction,
  });

  /// Symbol the quote belongs to.
  final String symbol;

  /// Price of the most recent tick.
  final Money lastTradedPrice;

  /// Previous session's close, used for change and change %.
  final Money previousClose;

  /// Direction of the most recent move.
  final PriceDirection direction;

  /// Absolute change against the previous close.
  Money get change => lastTradedPrice - previousClose;

  /// Change against the previous close in basis points (10000 = 100%).
  int get changeBasisPoints => change.percentOfBasisPoints(previousClose);

  @override
  List<Object?> get props => <Object?>[symbol, lastTradedPrice, previousClose, direction];
}
