import 'entities/candle.dart';

/// Groups a run of prices into candlesticks.
///
/// The mock feed only carries the current session's ticks, so a candle here is
/// a run of consecutive ticks rather than a clock period. That keeps the chart
/// honest: every candle is drawn from prices the app actually received.
List<Candle> buildCandles(List<int> prices, {int ticksPerCandle = 4}) {
  if (prices.isEmpty) return const <Candle>[];
  final size = ticksPerCandle < 1 ? 1 : ticksPerCandle;
  final candles = <Candle>[];
  for (var start = 0; start < prices.length; start += size) {
    final end = start + size > prices.length ? prices.length : start + size;
    var high = prices[start];
    var low = prices[start];
    for (var index = start + 1; index < end; index++) {
      final price = prices[index];
      if (price > high) high = price;
      if (price < low) low = price;
    }
    candles.add(
      Candle(
        open: prices[start],
        high: high,
        low: low,
        close: prices[end - 1],
      ),
    );
  }
  return List<Candle>.unmodifiable(candles);
}

/// Ticks per candle that yields roughly [targetCandles] candles for [tickCount].
int ticksPerCandleFor(int tickCount, {int targetCandles = 30}) {
  if (tickCount < 2) return 1;
  final grouped = (tickCount / targetCandles).ceil();
  return grouped < 2 ? 2 : grouped;
}
