import 'package:equatable/equatable.dart';

import '../../../market/domain/entities/quote.dart';
import '../../domain/entities/trade_order.dart';
import '../../domain/entities/wallet.dart';

/// Everything that can happen on the trade ticket.
sealed class TicketEvent extends Equatable {
  const TicketEvent();

  @override
  List<Object?> get props => const <Object?>[];
}

/// The ticket opened for a symbol.
final class TicketStarted extends TicketEvent {
  /// Creates the event.
  const TicketStarted({required this.symbol, this.side = OrderSide.buy});

  /// Symbol pre-filled from the row the person tapped.
  final String symbol;

  /// Side the ticket opens on, so a Sell button lands on the sell side.
  final OrderSide side;

  @override
  List<Object?> get props => <Object?>[symbol, side];
}

/// The person switched between buy and sell.
final class TicketSideChanged extends TicketEvent {
  /// Creates the event.
  const TicketSideChanged(this.side);

  /// The side now selected.
  final OrderSide side;

  @override
  List<Object?> get props => <Object?>[side];
}

/// The person typed in the quantity field.
final class TicketQuantityChanged extends TicketEvent {
  /// Creates the event.
  const TicketQuantityChanged(this.quantityText);

  /// Raw text from the field.
  final String quantityText;

  @override
  List<Object?> get props => <Object?>[quantityText];
}

/// The person pressed place order.
final class TicketSubmitted extends TicketEvent {
  /// Creates the event.
  const TicketSubmitted();
}

/// A new price arrived for the symbol.
final class TicketQuoteUpdated extends TicketEvent {
  /// Creates the event.
  const TicketQuoteUpdated(this.quote);

  /// Latest quote.
  final Quote quote;

  @override
  List<Object?> get props => <Object?>[quote];
}

/// The wallet changed, for example because another order was filled.
final class TicketWalletUpdated extends TicketEvent {
  /// Creates the event.
  const TicketWalletUpdated(this.wallet);

  /// Latest wallet.
  final Wallet wallet;

  @override
  List<Object?> get props => <Object?>[wallet];
}
