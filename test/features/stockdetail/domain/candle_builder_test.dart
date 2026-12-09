import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/features/stockdetail/domain/candle_builder.dart';
import 'package:trading_app/features/stockdetail/domain/entities/stock_fundamentals.dart';

void main() {
  group('buildCandles', () {
    test('no prices means no candles', () {
      expect(buildCandles(const <int>[]), isEmpty);
    });

    test('a single price becomes one flat candle with its volume', () {
      final candles = buildCandles(<int>[410000]);

      expect(candles, hasLength(1));
      expect(candles.single.open, 410000);
      expect(candles.single.high, 410000);
      expect(candles.single.low, 410000);
      expect(candles.single.close, 410000);
      expect(candles.single.isUp, isTrue);
      expect(candles.single.volume, greaterThan(0));
    });

    test('each run of ticks takes its open, high, low and close', () {
      final candles = buildCandles(
        <int>[100, 130, 90, 120, 200, 180, 210, 190],
        ticksPerCandle: 4,
      );

      expect(candles, hasLength(2));
      expect(candles.first.open, 100);
      expect(candles.first.high, 130);
      expect(candles.first.low, 90);
      expect(candles.first.close, 120);
      expect(candles.first.isUp, isTrue);
      expect(candles.last.open, 200);
      expect(candles.last.high, 210);
      expect(candles.last.low, 180);
      expect(candles.last.close, 190);
      expect(candles.last.isUp, isFalse);
    });

    test('a partial last run still becomes a candle', () {
      final candles = buildCandles(<int>[10, 20, 30, 40, 50], ticksPerCandle: 2);

      expect(candles, hasLength(3));
      expect(candles.last.open, 50);
      expect(candles.last.close, 50);
    });

    test('the same window always produces the same volumes', () {
      final first = buildCandles(<int>[100, 110, 120, 130], ticksPerCandle: 2);
      final second = buildCandles(<int>[100, 110, 120, 130], ticksPerCandle: 2);

      expect(first.map((c) => c.volume), second.map((c) => c.volume));
    });
  });

  group('ticksPerCandleFor', () {
    test('never builds a candle from a single tick', () {
      expect(ticksPerCandleFor(0, targetCandles: 45), 1);
      expect(ticksPerCandleFor(1, targetCandles: 45), 1);
      expect(ticksPerCandleFor(20, targetCandles: 45), 2);
    });

    test('groups ticks once the run is longer than the target', () {
      expect(ticksPerCandleFor(450, targetCandles: 45), 10);
      expect(ticksPerCandleFor(91, targetCandles: 45), 3);
    });
  });

  group('vwapOf', () {
    test('sits between the lowest and highest price of the window', () {
      final prices = <int>[100, 130, 90, 120];
      final vwap = vwapOf(prices);

      expect(vwap, greaterThanOrEqualTo(90));
      expect(vwap, lessThanOrEqualTo(130));
    });

    test('is empty-safe', () {
      expect(vwapOf(const <int>[]), 0);
    });
  });

  group('fundamentalsFor', () {
    test('the 52 week range contains the current price', () {
      final fundamentals = fundamentalsFor(
        symbol: 'TCS',
        previousClose: 410000,
        lastPrice: 420000,
      );

      expect(fundamentals.weekLow, lessThan(420000));
      expect(fundamentals.weekHigh, greaterThan(420000));
    });

    test('circuits sit at plus and minus twenty percent', () {
      final fundamentals = fundamentalsFor(
        symbol: 'TCS',
        previousClose: 410000,
        lastPrice: 410000,
      );

      expect(fundamentals.lowerCircuit, 328000);
      expect(fundamentals.upperCircuit, 492000);
    });

    test('the same symbol always gets the same range', () {
      final first =
          fundamentalsFor(symbol: 'INFY', previousClose: 185000, lastPrice: 185000);
      final second =
          fundamentalsFor(symbol: 'INFY', previousClose: 185000, lastPrice: 190000);

      expect(first.weekLow, second.weekLow);
      expect(first.weekHigh, second.weekHigh);
    });
  });
}
