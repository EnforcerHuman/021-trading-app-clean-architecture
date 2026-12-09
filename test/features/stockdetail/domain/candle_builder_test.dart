import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/features/stockdetail/domain/candle_builder.dart';

void main() {
  group('buildCandles', () {
    test('no prices means no candles', () {
      expect(buildCandles(const <int>[]), isEmpty);
    });

    test('a single price becomes one flat candle', () {
      final candles = buildCandles(<int>[410000]);

      expect(candles, hasLength(1));
      expect(candles.single.open, 410000);
      expect(candles.single.high, 410000);
      expect(candles.single.low, 410000);
      expect(candles.single.close, 410000);
      expect(candles.single.isUp, isTrue);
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
  });

  group('ticksPerCandleFor', () {
    test('never builds a candle from a single tick', () {
      expect(ticksPerCandleFor(0, targetCandles: 30), 1);
      expect(ticksPerCandleFor(1, targetCandles: 30), 1);
      expect(ticksPerCandleFor(20, targetCandles: 30), 2);
    });

    test('groups ticks once the run is longer than the target', () {
      expect(ticksPerCandleFor(300, targetCandles: 30), 10);
      expect(ticksPerCandleFor(31, targetCandles: 30), 2);
    });
  });
}
