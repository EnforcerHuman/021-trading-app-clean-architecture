import 'package:equatable/equatable.dart';

import '../../domain/entities/position.dart';

/// How the holdings list can be ordered.
enum HoldingSort {
  /// Highest profit first; the default.
  profitLoss,

  /// Alphabetical by symbol.
  symbol,

  /// Largest current value first.
  currentValue,
}

/// Everything that can happen on the holdings screen.
sealed class HoldingsEvent extends Equatable {
  const HoldingsEvent();

  @override
  List<Object?> get props => const <Object?>[];
}

/// The screen opened and needs live positions.
final class HoldingsStarted extends HoldingsEvent {
  /// Creates the event.
  const HoldingsStarted();
}

/// The person asked to try again after a failure.
final class HoldingsRetryRequested extends HoldingsEvent {
  /// Creates the event.
  const HoldingsRetryRequested();
}

/// The person picked a different order.
final class HoldingsSortChanged extends HoldingsEvent {
  /// Creates the event.
  const HoldingsSortChanged(this.sort);

  /// The order to use.
  final HoldingSort sort;

  @override
  List<Object?> get props => <Object?>[sort];
}

/// Positions were revalued at the latest prices.
final class HoldingsPositionsUpdated extends HoldingsEvent {
  /// Creates the event.
  const HoldingsPositionsUpdated(this.positions);

  /// Every holding valued at its current price.
  final List<Position> positions;

  @override
  List<Object?> get props => <Object?>[positions];
}

/// The positions stream failed.
final class HoldingsStreamFailed extends HoldingsEvent {
  /// Creates the event.
  const HoldingsStreamFailed();
}
