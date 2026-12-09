import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/features/stockdetail/domain/entities/chart_range.dart';
import 'package:trading_app/features/stockdetail/domain/entities/stock_fundamentals.dart';
import 'package:trading_app/features/stockdetail/domain/price_series_builder.dart';

void main() {
  const fundamentals = StockFundamentals(
    weekLow: 260000,
    weekHigh: 560000,
    lowerCircuit: 328000,
    upperCircuit: 492000,
    sessionVolume: 0,
  );

  group('buildPriceSeries', () {
    test('fills the range with candles even before any tick arrives', () {
      final series = buildPriceSeries(
        symbol: 'HDFCBANK',
        range: ChartRange.oneDay,
        previousClose: 410000,
        lastPrice: 0,
        fundamentals: fundamentals,
      );

      expect(series, hasLength(ChartRange.oneDay.candleCount));
      expect(series.first.open, greaterThan(0));
    });

    test('the same symbol and range always give the same series', () {
      final first = buildPriceSeries(
        symbol: 'HDFCBANK',
        range: ChartRange.oneYear,
        previousClose: 410000,
        lastPrice: 411000,
        fundamentals: fundamentals,
      );
      final second = buildPriceSeries(
        symbol: 'HDFCBANK',
        range: ChartRange.oneYear,
        previousClose: 410000,
        lastPrice: 411000,
        fundamentals: fundamentals,
      );

      expect(first.map((c) => c.close), second.map((c) => c.close));
    });

    test('every price stays inside the 52 week range', () {
      final series = buildPriceSeries(
        symbol: 'INFY',
        range: ChartRange.fiveYears,
        previousClose: 410000,
        lastPrice: 420000,
        fundamentals: fundamentals,
      );

      for (final candle in series) {
        expect(candle.low, greaterThanOrEqualTo(fundamentals.weekLow));
        expect(candle.high, lessThanOrEqualTo(fundamentals.weekHigh));
      }
    });

    test('the series ends on the live price', () {
      final series = buildPriceSeries(
        symbol: 'TCS',
        range: ChartRange.oneMonth,
        previousClose: 410000,
        lastPrice: 415500,
        fundamentals: fundamentals,
      );

      expect(series.last.close, 415500);
    });

    test('a live tick extends the newest candle', () {
      final series = buildPriceSeries(
        symbol: 'TCS',
        range: ChartRange.oneDay,
        previousClose: 410000,
        lastPrice: 410000,
        fundamentals: fundamentals,
      );
      final updated = withLivePrice(series, 430000);

      expect(updated, hasLength(series.length));
      expect(updated.last.close, 430000);
      expect(updated.last.high, greaterThanOrEqualTo(430000));
    });
  });
}
