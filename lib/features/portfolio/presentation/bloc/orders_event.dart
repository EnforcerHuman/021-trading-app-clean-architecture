import 'package:equatable/equatable.dart';

import '../../domain/entities/trade_order.dart';

/// Everything that can happen on the orders screen.
sealed class OrdersEvent extends Equatable {
  const OrdersEvent();

  @override
  List<Object?> get props => const <Object?>[];
}

/// The screen opened and needs the history.
final class OrdersStarted extends OrdersEvent {
  /// Creates the event.
  const OrdersStarted();
}

/// The person asked to try again after a failure.
final class OrdersRetryRequested extends OrdersEvent {
  /// Creates the event.
  const OrdersRetryRequested();
}

/// The history changed, for example because an order was just filled.
final class OrdersUpdated extends OrdersEvent {
  /// Creates the event.
  const OrdersUpdated(this.orders);

  /// Every filled order, newest first.
  final List<TradeOrder> orders;

  @override
  List<Object?> get props => <Object?>[orders];
}

/// The history stream failed.
final class OrdersStreamFailed extends OrdersEvent {
  /// Creates the event.
  const OrdersStreamFailed();
}
