import 'package:equatable/equatable.dart';

import '../../../../core/entities/money.dart';

/// Which way an order goes.
enum OrderSide {
  /// Buy shares with wallet cash.
  buy,

  /// Sell shares already held.
  sell,
}

/// A filled simulated order.
class TradeOrder extends Equatable {
  /// Creates an order.
  const TradeOrder({
    required this.id,
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.price,
    required this.executedAt,
  });

  /// Unique identifier, also used by the confirmation route.
  final String id;

  /// Symbol traded.
  final String symbol;

  /// Buy or sell.
  final OrderSide side;

  /// Shares traded.
  final int quantity;

  /// Price each share executed at.
  final Money price;

  /// When the order was filled.
  final DateTime executedAt;

  /// Total value of the order: quantity times price.
  Money get value => price.times(quantity);

  @override
  List<Object?> get props => <Object?>[id, symbol, side, quantity, price, executedAt];
}
