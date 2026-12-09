import 'package:equatable/equatable.dart';

import '../../domain/entities/stock.dart';

/// Everything the market screen can show.
sealed class MarketState extends Equatable {
  const MarketState();

  @override
  List<Object?> get props => const <Object?>[];
}

/// Nothing has been requested yet.
final class MarketInitial extends MarketState {
  /// Creates the state.
  const MarketInitial();
}

/// The stock list is being loaded.
final class MarketLoading extends MarketState {
  /// Creates the state.
  const MarketLoading();
}

/// The stock list and tick rate are known.
final class MarketLoaded extends MarketState {
  /// Creates the state.
  const MarketLoaded({
    required this.stocks,
    required this.tickRate,
    this.actionError,
  });

  /// Stocks in display order.
  final List<Stock> stocks;

  /// Ticks per second the feed is emitting.
  final int tickRate;

  /// Message from the last action that failed, shown once and then cleared.
  final String? actionError;

  /// Copy with a new tick rate, and optionally a new action error.
  MarketLoaded copyWith({int? tickRate, String? actionError, bool clearActionError = false}) =>
      MarketLoaded(
        stocks: stocks,
        tickRate: tickRate ?? this.tickRate,
        actionError: clearActionError ? null : (actionError ?? this.actionError),
      );

  @override
  List<Object?> get props => <Object?>[stocks, tickRate, actionError];
}

/// The stock list could not be loaded.
final class MarketFailure extends MarketState {
  /// Creates the state with a message ready to show.
  const MarketFailure(this.message);

  /// What to tell the person.
  final String message;

  @override
  List<Object?> get props => <Object?>[message];
}
