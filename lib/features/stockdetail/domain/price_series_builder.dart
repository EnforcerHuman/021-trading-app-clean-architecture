import 'candle_builder.dart';
import 'entities/candle.dart';
import 'entities/chart_range.dart';
import 'entities/stock_fundamentals.dart';

/// Builds the price history a chart draws when the feed itself carries no
/// history.
///
/// This is a demo feed, so the history is generated rather than fetched, but it
/// is generated deterministically: the same symbol and range always produce the
/// same series, every price stays inside the symbol's 52 week range, and the
/// newest candle is anchored to the live price so the chart and the header can
/// never disagree.
List<Candle> buildPriceSeries({
  required String symbol,
  required ChartRange range,
  required int previousClose,
  required int lastPrice,
  required StockFundamentals fundamentals,
}) {
  if (previousClose <= 0) return const <Candle>[];
  final seed = _seedFor(symbol, range);
  final random = _Lcg(seed);
  final floor = fundamentals.weekLow <= 0 ? previousClose ~/ 2 : fundamentals.weekLow;
  final ceiling = fundamentals.weekHigh <= 0 ? previousClose * 2 : fundamentals.weekHigh;
  final anchor = lastPrice > 0 ? lastPrice : previousClose;

  final volatility = switch (range) {
    ChartRange.oneDay => 0.0016,
    ChartRange.oneWeek => 0.004,
    ChartRange.oneMonth => 0.008,
    ChartRange.threeMonths => 0.011,
    ChartRange.sixMonths => 0.014,
    ChartRange.oneYear => 0.018,
    ChartRange.fiveYears => 0.024,
    ChartRange.all => 0.03,
  };

  // Walk backwards from the anchor so the series always ends on the live price,
  // then reverse it into reading order.
  final closes = <int>[anchor];
  var price = anchor.toDouble();
  for (var index = 1; index < range.candleCount; index++) {
    final drift = (random.nextDouble() - 0.5) * 2 * volatility;
    price = (price * (1 + drift)).clamp(floor * 1.001, ceiling * 0.999);
    closes.add(price.round());
  }
  final ordered = closes.reversed.toList();

  final candles = <Candle>[];
  for (var index = 0; index < ordered.length; index++) {
    final close = ordered[index];
    final open = index == 0 ? ordered.first : ordered[index - 1];
    final swing = (close - open).abs() + (close * volatility * 0.6).round();
    final high = (open > close ? open : close) + swing;
    final low = (open < close ? open : close) - swing;
    candles.add(
      Candle(
        open: open,
        high: high > ceiling ? ceiling : high,
        low: low < floor ? floor : low,
        close: close,
        volume: volumeForTick(index, close, range.index + 1),
      ),
    );
  }
  return List<Candle>.unmodifiable(candles);
}

/// Replaces the newest candle's close with the live price, extending its high
/// and low so the last candle keeps telling the truth about the session.
List<Candle> withLivePrice(List<Candle> candles, int lastPrice) {
  if (candles.isEmpty || lastPrice <= 0) return candles;
  final last = candles.last;
  final updated = Candle(
    open: last.open,
    high: lastPrice > last.high ? lastPrice : last.high,
    low: lastPrice < last.low ? lastPrice : last.low,
    close: lastPrice,
    volume: last.volume,
  );
  return List<Candle>.unmodifiable(<Candle>[...candles.take(candles.length - 1), updated]);
}

int _seedFor(String symbol, ChartRange range) {
  var hash = 2166136261;
  for (final unit in symbol.codeUnits) {
    hash = (hash ^ unit) * 16777619 & 0x7fffffff;
  }
  return (hash + range.index * 7919) & 0x7fffffff;
}

/// Small deterministic generator, so a rebuild of the same chart is identical.
class _Lcg {
  _Lcg(this._state);

  int _state;

  double nextDouble() {
    _state = (_state * 1103515245 + 12345) & 0x7fffffff;
    return _state / 0x7fffffff;
  }
}
