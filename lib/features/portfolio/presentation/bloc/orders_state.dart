import 'package:equatable/equatable.dart';

import '../../domain/entities/trade_order.dart';

/// Everything the orders screen can show.
sealed class OrdersState extends Equatable {
  const OrdersState();

  @override
  List<Object?> get props => const <Object?>[];
}

/// Nothing has been requested yet.
final class OrdersInitial extends OrdersState {
  /// Creates the state.
  const OrdersInitial();
}

/// The history is being loaded.
final class OrdersLoading extends OrdersState {
  /// Creates the state.
  const OrdersLoading();
}

/// The history is known.
final class OrdersLoaded extends OrdersState {
  /// Creates the state.
  const OrdersLoaded(this.orders);

  /// Every filled order, newest first.
  final List<TradeOrder> orders;

  @override
  List<Object?> get props => <Object?>[orders];
}

/// The history could not be loaded.
final class OrdersFailure extends OrdersState {
  /// Creates the state with a message ready to show.
  const OrdersFailure(this.message);

  /// What to tell the person.
  final String message;

  @override
  List<Object?> get props => <Object?>[message];
}
