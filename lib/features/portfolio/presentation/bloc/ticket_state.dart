import 'package:equatable/equatable.dart';

import '../../../../core/entities/money.dart';
import '../../../../core/entities/price_direction.dart';
import '../../domain/entities/trade_order.dart';

/// Everything the trade ticket can show.
sealed class TicketState extends Equatable {
  const TicketState();

  @override
  List<Object?> get props => const <Object?>[];
}

/// The ticket is loading the balance and the first price.
final class TicketLoading extends TicketState {
  /// Creates the state.
  const TicketLoading();
}

/// The ticket is ready to take an order.
final class TicketReady extends TicketState {
  /// Creates the state.
  const TicketReady({
    required this.symbol,
    required this.side,
    required this.quantityText,
    required this.orderValue,
    this.lastTradedPrice,
    this.lastDirection,
    this.walletBalance,
    this.quantityError,
    this.submitError,
    this.isSubmitting = false,
  });

  /// Symbol being traded.
  final String symbol;

  /// Buy or sell.
  final OrderSide side;

  /// Raw text in the quantity field.
  final String quantityText;

  /// Quantity times the current price, recomputed on every tick.
  final Money orderValue;

  /// Current price, or null until the first tick arrives.
  final Money? lastTradedPrice;

  /// Direction of the last price move, used for the price flash.
  final PriceDirection? lastDirection;

  /// Cash available, or null until the wallet loads.
  final Money? walletBalance;

  /// Inline error for the quantity field.
  final String? quantityError;

  /// Error from the last submission attempt.
  final String? submitError;

  /// Whether a submission is in flight.
  final bool isSubmitting;

  /// Whether the order can be submitted right now.
  bool get canSubmit => !isSubmitting && quantityError == null && quantityText.trim().isNotEmpty;

  /// Copy with new field values.
  TicketReady copyWith({
    OrderSide? side,
    String? quantityText,
    Money? orderValue,
    Money? lastTradedPrice,
    PriceDirection? lastDirection,
    Money? walletBalance,
    String? quantityError,
    String? submitError,
    bool? isSubmitting,
    bool clearQuantityError = false,
    bool clearSubmitError = false,
  }) =>
      TicketReady(
        symbol: symbol,
        side: side ?? this.side,
        quantityText: quantityText ?? this.quantityText,
        orderValue: orderValue ?? this.orderValue,
        lastTradedPrice: lastTradedPrice ?? this.lastTradedPrice,
        lastDirection: lastDirection ?? this.lastDirection,
        walletBalance: walletBalance ?? this.walletBalance,
        quantityError: clearQuantityError ? null : (quantityError ?? this.quantityError),
        submitError: clearSubmitError ? null : (submitError ?? this.submitError),
        isSubmitting: isSubmitting ?? this.isSubmitting,
      );

  @override
  List<Object?> get props => <Object?>[
        symbol,
        side,
        quantityText,
        orderValue,
        lastTradedPrice,
        lastDirection,
        walletBalance,
        quantityError,
        submitError,
        isSubmitting,
      ];
}

/// The order was filled.
final class TicketPlaced extends TicketState {
  /// Creates the state.
  const TicketPlaced(this.order);

  /// The filled order, used by the confirmation screen.
  final TradeOrder order;

  @override
  List<Object?> get props => <Object?>[order];
}

/// The ticket could not load.
final class TicketFailure extends TicketState {
  /// Creates the state with a message ready to show.
  const TicketFailure(this.message);

  /// What to tell the person.
  final String message;

  @override
  List<Object?> get props => <Object?>[message];
}
