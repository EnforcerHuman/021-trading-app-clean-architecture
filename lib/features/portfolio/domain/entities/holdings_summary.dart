import 'package:equatable/equatable.dart';

import '../../../../core/entities/money.dart';
import 'position.dart';

/// Totals shown above the holdings list.
class HoldingsSummary extends Equatable {
  /// Creates a summary.
  const HoldingsSummary({required this.investedValue, required this.currentValue});

  /// Adds up [positions] into a summary.
  factory HoldingsSummary.fromPositions(Iterable<Position> positions) {
    var invested = const Money.zero();
    var current = const Money.zero();
    for (final position in positions) {
      invested = invested + position.investedValue;
      current = current + position.currentValue;
    }
    return HoldingsSummary(investedValue: invested, currentValue: current);
  }

  /// Total amount spent on everything held.
  final Money investedValue;

  /// Total market value of everything held.
  final Money currentValue;

  /// Profit or loss across the portfolio.
  Money get profitLoss => currentValue - investedValue;

  /// Profit or loss as basis points of the amount invested.
  int get profitLossBasisPoints => profitLoss.percentOfBasisPoints(investedValue);

  @override
  List<Object?> get props => <Object?>[investedValue, currentValue];
}
