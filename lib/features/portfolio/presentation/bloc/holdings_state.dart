import 'package:equatable/equatable.dart';

import '../../domain/entities/holdings_summary.dart';
import '../../domain/entities/position.dart';
import 'holdings_event.dart';

/// Everything the holdings screen can show.
sealed class HoldingsState extends Equatable {
  const HoldingsState();

  @override
  List<Object?> get props => const <Object?>[];
}

/// Nothing has been requested yet.
final class HoldingsInitial extends HoldingsState {
  /// Creates the state.
  const HoldingsInitial();
}

/// Positions are being loaded.
final class HoldingsLoading extends HoldingsState {
  /// Creates the state.
  const HoldingsLoading();
}

/// Positions are known and sorted.
final class HoldingsLoaded extends HoldingsState {
  /// Creates the state.
  const HoldingsLoaded({
    required this.positions,
    required this.summary,
    required this.sort,
  });

  /// Positions in display order.
  final List<Position> positions;

  /// Totals across [positions].
  final HoldingsSummary summary;

  /// Order currently applied.
  final HoldingSort sort;

  /// Whether the portfolio is empty.
  bool get isEmpty => positions.isEmpty;

  @override
  List<Object?> get props => <Object?>[positions, summary, sort];
}

/// Positions could not be loaded.
final class HoldingsFailure extends HoldingsState {
  /// Creates the state with a message ready to show.
  const HoldingsFailure(this.message);

  /// What to tell the person.
  final String message;

  @override
  List<Object?> get props => <Object?>[message];
}
