import 'package:equatable/equatable.dart';

import '../../../market/domain/entities/stock.dart';
import '../../domain/entities/watchlist.dart';

/// Everything the watchlists screen can show.
sealed class WatchlistState extends Equatable {
  const WatchlistState();

  @override
  List<Object?> get props => const <Object?>[];
}

/// Nothing has been requested yet.
final class WatchlistInitial extends WatchlistState {
  /// Creates the state.
  const WatchlistInitial();
}

/// Watchlists are being loaded.
final class WatchlistLoading extends WatchlistState {
  /// Creates the state.
  const WatchlistLoading();
}

/// Watchlists and the stock universe are known.
final class WatchlistLoaded extends WatchlistState {
  /// Creates the state.
  const WatchlistLoaded({
    required this.watchlists,
    required this.stocks,
    this.actionError,
  });

  /// Saved watchlists in display order.
  final List<Watchlist> watchlists;

  /// The stocks that can be added, used by the picker.
  final List<Stock> stocks;

  /// Message from the last action that failed, shown once and then cleared.
  final String? actionError;

  /// Copy with new data and/or a new action error.
  WatchlistLoaded copyWith({
    List<Watchlist>? watchlists,
    List<Stock>? stocks,
    String? actionError,
    bool clearActionError = false,
  }) =>
      WatchlistLoaded(
        watchlists: watchlists ?? this.watchlists,
        stocks: stocks ?? this.stocks,
        actionError: clearActionError ? null : (actionError ?? this.actionError),
      );

  @override
  List<Object?> get props => <Object?>[watchlists, stocks, actionError];
}

/// Watchlists could not be loaded.
final class WatchlistFailure extends WatchlistState {
  /// Creates the state with a message ready to show.
  const WatchlistFailure(this.message);

  /// What to tell the person.
  final String message;

  @override
  List<Object?> get props => <Object?>[message];
}
