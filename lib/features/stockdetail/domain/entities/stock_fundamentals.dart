import 'package:equatable/equatable.dart';

/// The figures a stock detail screen shows that the live tick stream does not
/// carry: the 52-week range, the day's circuits and the session's share volume.
///
/// This is a demo feed, so these are generated per symbol once and then stay
/// put: the same symbol always shows the same 52-week range and circuits, and
/// the range always contains the price on screen.
class StockFundamentals extends Equatable {
  /// Creates the fundamentals.
  const StockFundamentals({
    required this.weekLow,
    required this.weekHigh,
    required this.lowerCircuit,
    required this.upperCircuit,
    required this.sessionVolume,
  });

  /// Lowest price of the last 52 weeks, in paise.
  final int weekLow;

  /// Highest price of the last 52 weeks, in paise.
  final int weekHigh;

  /// Lowest price allowed today, in paise.
  final int lowerCircuit;

  /// Highest price allowed today, in paise.
  final int upperCircuit;

  /// Shares traded so far this session.
  final int sessionVolume;

  @override
  List<Object?> get props =>
      <Object?>[weekLow, weekHigh, lowerCircuit, upperCircuit, sessionVolume];
}

/// Builds the fundamentals for [symbol] from its previous close and the price
/// currently on screen.
///
/// Everything is derived from the previous close with a stable per-symbol
/// spread, so the 52-week range always contains the current price and the
/// circuits sit at plus and minus 20 percent.
StockFundamentals fundamentalsFor({
  required String symbol,
  required int previousClose,
  required int lastPrice,
}) {
  if (previousClose <= 0) {
    return const StockFundamentals(
      weekLow: 0,
      weekHigh: 0,
      lowerCircuit: 0,
      upperCircuit: 0,
      sessionVolume: 0,
    );
  }
  final seed = symbol.codeUnits.fold<int>(7, (int a, int b) => a * 31 + b).abs();
  final lowFactor = 62 + seed % 10; // 62% to 71% of the previous close
  final highFactor = 136 + seed % 18; // 136% to 153% of the previous close
  var weekLow = previousClose * lowFactor ~/ 100;
  var weekHigh = previousClose * highFactor ~/ 100;
  final anchor = lastPrice <= 0 ? previousClose : lastPrice;
  if (anchor < weekLow) weekLow = anchor * 96 ~/ 100;
  if (anchor > weekHigh) weekHigh = anchor * 104 ~/ 100;
  return StockFundamentals(
    weekLow: weekLow,
    weekHigh: weekHigh,
    lowerCircuit: previousClose * 80 ~/ 100,
    upperCircuit: previousClose * 120 ~/ 100,
    sessionVolume: 0,
  );
}
