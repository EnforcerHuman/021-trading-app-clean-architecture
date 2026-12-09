import 'entities/candle.dart';

/// Groups a run of prices into candlesticks.
///
/// The demo feed carries one price per tick and no exchange volume, so the
/// volume attached to each tick is generated from the tick's own index and
/// price: the same ticks always produce the same volumes, which keeps the bars
/// and the VWAP steady across rebuilds instead of flickering.
List<Candle> buildCandles(
  List<int> prices, {
  int ticksPerCandle = 4,
  int volumeSeed = 0,
}) {
  if (prices.isEmpty) return const <Candle>[];
  final size = ticksPerCandle < 1 ? 1 : ticksPerCandle;
  final candles = <Candle>[];
  for (var start = 0; start < prices.length; start += size) {
    final end = start + size > prices.length ? prices.length : start + size;
    var high = prices[start];
    var low = prices[start];
    var volume = 0;
    for (var index = start; index < end; index++) {
      final price = prices[index];
      if (price > high) high = price;
      if (price < low) low = price;
      volume += volumeForTick(index, price, volumeSeed);
    }
    candles.add(
      Candle(
        open: prices[start],
        high: high,
        low: low,
        close: prices[end - 1],
        volume: volume,
      ),
    );
  }
  return List<Candle>.unmodifiable(candles);
}

/// Ticks per candle that yields roughly [targetCandles] candles for [tickCount].
///
/// Two ticks is the floor: a candle built from a single tick has no open-to-close
/// move to show, so it would always read as flat.
int ticksPerCandleFor(int tickCount, {int targetCandles = 45}) {
  if (tickCount < 2) return 1;
  final grouped = (tickCount / targetCandles).ceil();
  return grouped < 2 ? 2 : grouped;
}

/// Shares that traded on the tick at [index] at [price].
///
/// Deterministic in the tick's index and price, so a rebuild of the same window
/// shows the same bars.
int volumeForTick(int index, int price, int volumeSeed) {
  final mixed = (index * 977 + price ~/ 5 + volumeSeed * 31).abs();
  return 900 + mixed % 4200;
}

/// Volume-weighted average of [prices] weighted by their generated volumes.
int vwapOf(List<int> prices, {int volumeSeed = 0}) {
  if (prices.isEmpty) return 0;
  var weighted = 0;
  var shares = 0;
  for (var index = 0; index < prices.length; index++) {
    final volume = volumeForTick(index, prices[index], volumeSeed);
    weighted += prices[index] * volume;
    shares += volume;
  }
  return shares == 0 ? prices.last : (weighted / shares).round();
}
