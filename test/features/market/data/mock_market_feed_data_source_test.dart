import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/core/error/exceptions.dart';
import 'package:trading_app/features/market/data/datasources/mock_market_feed_data_source.dart';
import 'package:trading_app/features/market/data/models/quote_model.dart';
import 'package:trading_app/features/market/domain/market_limits.dart';

void main() {
  group('MockMarketFeedDataSource', () {
    test('carries ten stocks starting at their previous close', () {
      final feed = MockMarketFeedDataSource();
      addTearDown(feed.dispose);

      expect(feed.stocks, hasLength(10));
      expect(feed.stocks.first.symbol, 'RELIANCE');
      for (final stock in feed.stocks) {
        expect(feed.latestQuote(stock.symbol).ltpPaise, stock.previousClosePaise);
      }
    });

    test('throws for a symbol it does not carry', () {
      final feed = MockMarketFeedDataSource();
      addTearDown(feed.dispose);

      expect(() => feed.latestQuote('NOPE'), throwsA(isA<UnknownSymbolException>()));
    });

    test('watchQuote emits the current quote first, then live ticks', () {
      fakeAsync((async) {
        final feed = MockMarketFeedDataSource();
        final quotes = <QuoteModel>[];
        final subscription = feed.watchQuote('TCS').listen(quotes.add);
        async.flushMicrotasks();

        expect(quotes, hasLength(1));
        expect(quotes.single.symbol, 'TCS');

        feed.start();
        async.elapse(const Duration(seconds: 2));

        expect(quotes.length, greaterThan(1));
        expect(quotes.every((quote) => quote.symbol == 'TCS'), isTrue);
        subscription.cancel();
        feed.dispose();
        async.flushMicrotasks();
      });
    });

    test('watchQuote reports unknown symbols as a stream error', () {
      final feed = MockMarketFeedDataSource();
      addTearDown(feed.dispose);

      expect(feed.watchQuote('NOPE'), emitsError(isA<UnknownSymbolException>()));
    });

    test('a symbol stream never receives another symbol tick', () {
      fakeAsync((async) {
        final feed = MockMarketFeedDataSource();
        final reliance = <QuoteModel>[];
        final infy = <QuoteModel>[];
        final a = feed.watchQuote('RELIANCE').listen(reliance.add);
        final b = feed.watchQuote('INFY').listen(infy.add);
        async.flushMicrotasks();

        feed.start();
        async.elapse(const Duration(seconds: 3));

        expect(reliance.length + infy.length, greaterThan(2));
        expect(reliance.every((quote) => quote.symbol == 'RELIANCE'), isTrue);
        expect(infy.every((quote) => quote.symbol == 'INFY'), isTrue);
        a.cancel();
        b.cancel();
        feed.dispose();
        async.flushMicrotasks();
      });
    });

    test('two listeners on one symbol share the same ticks', () {
      fakeAsync((async) {
        final feed = MockMarketFeedDataSource();
        final first = <QuoteModel>[];
        final second = <QuoteModel>[];
        final a = feed.watchQuote('SBIN').listen(first.add);
        final b = feed.watchQuote('SBIN').listen(second.add);
        async.flushMicrotasks();

        feed.start();
        async.elapse(const Duration(seconds: 1));

        expect(first, hasLength(second.length));
        expect(first.last.ltpPaise, second.last.ltpPaise);
        a.cancel();
        b.cancel();
        feed.dispose();
        async.flushMicrotasks();
      });
    });

    test('emits roughly the requested number of ticks per second', () {
      fakeAsync((async) {
        final feed = MockMarketFeedDataSource();
        var ticks = 0;
        final subscriptions = <Object>[];
        for (final stock in feed.stocks) {
          subscriptions.add(
            feed.watchQuote(stock.symbol).skip(1).listen((_) => ticks++),
          );
        }
        async.flushMicrotasks();

        feed.setTickRate(50);
        feed.start();
        async.elapse(const Duration(seconds: 2));

        // 50 ticks/s over 2 s, allowing for ticks that round to no price change.
        expect(ticks, greaterThan(50));
        expect(ticks, lessThanOrEqualTo(200));
        for (final subscription in subscriptions) {
          (subscription as dynamic).cancel();
        }
        feed.dispose();
        async.flushMicrotasks();
      });
    });

    test('clamps the tick rate to the supported range and notifies listeners', () {
      fakeAsync((async) {
        final feed = MockMarketFeedDataSource();
        final rates = <int>[];
        final subscription = feed.watchTickRate().listen(rates.add);

        expect(feed.tickRate, MarketLimits.defaultTickRate);
        feed.setTickRate(1000);
        async.flushMicrotasks();
        expect(feed.tickRate, MarketLimits.maxTickRate);
        expect(rates, <int>[MarketLimits.maxTickRate]);

        feed.setTickRate(0);
        async.flushMicrotasks();
        expect(feed.tickRate, MarketLimits.minTickRate);
        expect(rates.last, MarketLimits.minTickRate);

        feed.setTickRate(MarketLimits.minTickRate);
        async.flushMicrotasks();
        expect(rates, hasLength(2), reason: 'an unchanged rate is not re-emitted');

        subscription.cancel();
        feed.dispose();
        async.flushMicrotasks();
      });
    });

    test('keeps every price inside a ten percent band around its close', () {
      fakeAsync((async) {
        final feed = MockMarketFeedDataSource();
        final seen = <String, List<int>>{};
        final subscriptions = <Object>[];
        for (final stock in feed.stocks) {
          seen[stock.symbol] = <int>[];
          subscriptions.add(
            feed.watchQuote(stock.symbol).listen(
                  (quote) => seen[stock.symbol]!.add(quote.ltpPaise),
                ),
          );
        }
        async.flushMicrotasks();
        feed.setTickRate(MarketLimits.maxTickRate);
        feed.start();
        async.elapse(const Duration(seconds: 5));

        for (final stock in feed.stocks) {
          final lower = stock.previousClosePaise * 90 ~/ 100;
          final upper = stock.previousClosePaise * 110 ~/ 100;
          for (final price in seen[stock.symbol]!) {
            expect(price, inInclusiveRange(lower, upper), reason: stock.symbol);
          }
        }
        for (final subscription in subscriptions) {
          (subscription as dynamic).cancel();
        }
        feed.dispose();
        async.flushMicrotasks();
      });
    });
  });
}
