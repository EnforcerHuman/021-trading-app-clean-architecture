import 'package:equatable/equatable.dart';

/// Everything that can happen on the watchlists screen.
sealed class WatchlistEvent extends Equatable {
  const WatchlistEvent();

  @override
  List<Object?> get props => const <Object?>[];
}

/// The screen opened and needs the saved watchlists and the stock universe.
final class WatchlistStarted extends WatchlistEvent {
  /// Creates the event.
  const WatchlistStarted();
}

/// The person asked to try loading again after a failure.
final class WatchlistRetryRequested extends WatchlistEvent {
  /// Creates the event.
  const WatchlistRetryRequested();
}

/// The person named a new watchlist.
final class WatchlistCreated extends WatchlistEvent {
  /// Creates the event.
  const WatchlistCreated(this.name);

  /// Name typed by the person.
  final String name;

  @override
  List<Object?> get props => <Object?>[name];
}

/// The person renamed a watchlist.
final class WatchlistRenamed extends WatchlistEvent {
  /// Creates the event.
  const WatchlistRenamed({required this.watchlistId, required this.name});

  /// Watchlist being renamed.
  final String watchlistId;

  /// New name.
  final String name;

  @override
  List<Object?> get props => <Object?>[watchlistId, name];
}

/// The person deleted a watchlist.
final class WatchlistDeleted extends WatchlistEvent {
  /// Creates the event.
  const WatchlistDeleted(this.watchlistId);

  /// Watchlist being deleted.
  final String watchlistId;

  @override
  List<Object?> get props => <Object?>[watchlistId];
}

/// The person picked a stock in the picker.
final class WatchlistStockAdded extends WatchlistEvent {
  /// Creates the event.
  const WatchlistStockAdded({required this.watchlistId, required this.symbol});

  /// Watchlist receiving the stock.
  final String watchlistId;

  /// Symbol being added.
  final String symbol;

  @override
  List<Object?> get props => <Object?>[watchlistId, symbol];
}

/// The person removed a stock from a watchlist.
final class WatchlistStockRemoved extends WatchlistEvent {
  /// Creates the event.
  const WatchlistStockRemoved({required this.watchlistId, required this.symbol});

  /// Watchlist losing the stock.
  final String watchlistId;

  /// Symbol being removed.
  final String symbol;

  @override
  List<Object?> get props => <Object?>[watchlistId, symbol];
}

/// The person dragged a row to a new position.
final class WatchlistStockReordered extends WatchlistEvent {
  /// Creates the event.
  const WatchlistStockReordered({
    required this.watchlistId,
    required this.oldIndex,
    required this.newIndex,
  });

  /// Watchlist being reordered.
  final String watchlistId;

  /// Index the row came from.
  final int oldIndex;

  /// Index the row was dropped at.
  final int newIndex;

  @override
  List<Object?> get props => <Object?>[watchlistId, oldIndex, newIndex];
}
