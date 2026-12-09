// dartz helpers (left/right) infer their type from the expect matcher context,
// which the analyzer cannot see through in tests.
// ignore_for_file: inference_failure_on_function_invocation
import 'package:dartz/dartz.dart' show left, right;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:trading_app/core/error/exceptions.dart';
import 'package:trading_app/core/error/failures.dart';
import 'package:trading_app/core/network/network_info.dart';
import 'package:trading_app/core/utils/unit.dart';
import 'package:trading_app/features/market/data/datasources/market_feed_data_source.dart';
import 'package:trading_app/features/market/data/models/quote_model.dart';
import 'package:trading_app/features/market/data/models/stock_model.dart';
import 'package:trading_app/features/market/data/repositories/market_repository_impl.dart';
import 'package:trading_app/features/market/domain/market_limits.dart';

class _MockFeed extends Mock implements MarketFeedDataSource {}

class _MockNetworkInfo extends Mock implements NetworkInfo {}

void main() {
  late _MockFeed feed;
  late _MockNetworkInfo networkInfo;
  late MarketRepositoryImpl repository;

  setUp(() {
    feed = _MockFeed();
    networkInfo = _MockNetworkInfo();
    repository = MarketRepositoryImpl(feed, networkInfo);
  });

  group('getStocks', () {
    test('maps feed models to domain entities', () async {
      when(() => networkInfo.isConnected).thenAnswer((_) async => true);
      when(() => feed.stocks).thenReturn(const <StockModel>[
        StockModel(symbol: 'TCS', name: 'Tata Consultancy Services', previousClosePaise: 410000),
      ]);

      final result = await repository.getStocks();

      result.fold(
        (failure) => fail('expected a right, got $failure'),
        (stocks) {
          expect(stocks, hasLength(1));
          expect(stocks.single.symbol, 'TCS');
          expect(stocks.single.previousClose.paise, 410000);
        },
      );
    });

    test('returns NetworkFailure when offline', () async {
      when(() => networkInfo.isConnected).thenAnswer((_) async => false);

      expect(await repository.getStocks(), left(const NetworkFailure()));
    });
  });

  group('getLastTradedPrice', () {
    test('returns the latest price as Money', () async {
      when(() => networkInfo.isConnected).thenAnswer((_) async => true);
      when(() => feed.latestQuote('TCS')).thenReturn(
        const QuoteModel(symbol: 'TCS', ltpPaise: 410500, previousClosePaise: 410000, direction: 1),
      );

      final result = await repository.getLastTradedPrice('TCS');

      result.fold(
        (failure) => fail('expected a right, got $failure'),
        (price) => expect(price.paise, 410500),
      );
    });

    test('maps an unknown symbol exception to a failure', () async {
      when(() => networkInfo.isConnected).thenAnswer((_) async => true);
      when(() => feed.latestQuote('NOPE')).thenThrow(const UnknownSymbolException('NOPE'));

      expect(
        await repository.getLastTradedPrice('NOPE'),
        left(const UnknownSymbolFailure('NOPE')),
      );
    });

    test('returns NetworkFailure when offline', () async {
      when(() => networkInfo.isConnected).thenAnswer((_) async => false);

      expect(await repository.getLastTradedPrice('TCS'), left(const NetworkFailure()));
    });
  });

  group('setTickRate', () {
    test('forwards a rate inside the range to the feed', () async {
      expect(await repository.setTickRate(50), right(const Unit()));
      verify(() => feed.setTickRate(50)).called(1);
    });

    test('rejects a rate outside the range without touching the feed', () async {
      expect(
        await repository.setTickRate(MarketLimits.maxTickRate + 1),
        left(const InvalidInputFailure(InvalidInputReason.tickRateOutOfRange)),
      );
      expect(
        await repository.setTickRate(MarketLimits.minTickRate - 1),
        left(const InvalidInputFailure(InvalidInputReason.tickRateOutOfRange)),
      );
      verifyNever(() => feed.setTickRate(any()));
    });
  });

  test('getTickRate reads the feed rate', () async {
    when(() => feed.tickRate).thenReturn(25);

    expect(await repository.getTickRate(), right(25));
  });
}
