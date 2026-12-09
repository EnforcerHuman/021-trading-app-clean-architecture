import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart' show left, right;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:trading_app/core/entities/money.dart';
import 'package:trading_app/core/entities/price_direction.dart';
import 'package:trading_app/core/error/failures.dart';
import 'package:trading_app/core/usecases/usecase.dart';
import 'package:trading_app/core/utils/unit.dart';
import 'package:trading_app/features/market/domain/entities/quote.dart';
import 'package:trading_app/features/market/domain/entities/stock.dart';
import 'package:trading_app/features/market/domain/market_limits.dart';
import 'package:trading_app/features/market/domain/usecases/get_stocks.dart';
import 'package:trading_app/features/market/domain/usecases/get_tick_rate.dart';
import 'package:trading_app/features/market/domain/usecases/set_tick_rate.dart';
import 'package:trading_app/features/market/domain/usecases/watch_quote.dart';
import 'package:trading_app/features/market/domain/usecases/watch_tick_rate.dart';
import 'package:trading_app/features/market/presentation/bloc/market_bloc.dart';
import 'package:trading_app/features/market/presentation/bloc/market_event.dart';
import 'package:trading_app/features/market/presentation/bloc/market_state.dart';

class _MockGetStocks extends Mock implements GetStocks {}

class _MockGetTickRate extends Mock implements GetTickRate {}

class _MockWatchTickRate extends Mock implements WatchTickRate {}

class _MockSetTickRate extends Mock implements SetTickRate {}

class _MockWatchQuote extends Mock implements WatchQuote {}

void main() {
  late _MockGetStocks getStocks;
  late _MockGetTickRate getTickRate;
  late _MockWatchTickRate watchTickRate;
  late _MockSetTickRate setTickRate;
  late _MockWatchQuote watchQuote;

  const tcs = Stock(
    symbol: 'TCS',
    name: 'Tata Consultancy Services',
    previousClose: Money.fromPaise(410000),
  );

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const WatchQuoteParams(symbol: 'TCS'));
    registerFallbackValue(const SetTickRateParams(ticksPerSecond: 10));
  });

  setUp(() {
    getStocks = _MockGetStocks();
    getTickRate = _MockGetTickRate();
    watchTickRate = _MockWatchTickRate();
    setTickRate = _MockSetTickRate();
    watchQuote = _MockWatchQuote();

    when(() => getStocks(any())).thenAnswer((_) async => right(<Stock>[tcs]));
    when(() => getTickRate(any())).thenAnswer((_) async => right(MarketLimits.defaultTickRate));
    when(() => watchTickRate(any())).thenAnswer((_) => const Stream<int>.empty());
    when(() => setTickRate(any())).thenAnswer((_) async => right(const Unit()));
    when(() => watchQuote(any())).thenAnswer(
      (_) => Stream<Quote>.value(
        const Quote(
          symbol: 'TCS',
          lastTradedPrice: Money.fromPaise(410000),
          previousClose: Money.fromPaise(410000),
          direction: PriceDirection.flat,
        ),
      ),
    );
  });

  MarketBloc build() => MarketBloc(getStocks, getTickRate, watchTickRate, setTickRate, watchQuote);

  blocTest<MarketBloc, MarketState>(
    'loading the market emits the stocks and the tick rate',
    build: build,
    act: (MarketBloc bloc) => bloc.add(const MarketStarted()),
    expect: () => <Matcher>[
      isA<MarketLoading>(),
      isA<MarketLoaded>()
          .having((MarketLoaded state) => state.stocks, 'stocks', <Stock>[tcs])
          .having(
            (MarketLoaded state) => state.tickRate,
            'tickRate',
            MarketLimits.defaultTickRate,
          ),
    ],
  );

  blocTest<MarketBloc, MarketState>(
    'a stock list failure becomes a message',
    build: build,
    setUp: () => when(() => getStocks(any()))
        .thenAnswer((_) async => left(const ServerFailure('down'))),
    act: (MarketBloc bloc) => bloc.add(const MarketStarted()),
    expect: () => <Matcher>[isA<MarketLoading>(), isA<MarketFailure>()],
  );

  blocTest<MarketBloc, MarketState>(
    'changing the tick rate goes through the use case',
    build: build,
    act: (MarketBloc bloc) async {
      bloc.add(const MarketStarted());
      await Future<void>.delayed(Duration.zero);
      bloc.add(const MarketTickRateChanged(50));
    },
    skip: 2,
    expect: () => <Matcher>[
      isA<MarketLoaded>().having((MarketLoaded state) => state.tickRate, 'tickRate', 50),
    ],
    verify: (_) => verify(() => setTickRate(any())).called(1),
  );

  blocTest<MarketBloc, MarketState>(
    'a rejected tick rate is reported without changing the rate',
    build: build,
    setUp: () => when(() => setTickRate(any())).thenAnswer(
      (_) async => left(const InvalidInputFailure(InvalidInputReason.tickRateOutOfRange)),
    ),
    act: (MarketBloc bloc) async {
      bloc.add(const MarketStarted());
      await Future<void>.delayed(Duration.zero);
      bloc.add(const MarketTickRateChanged(5000));
    },
    skip: 2,
    expect: () => <Matcher>[
      isA<MarketLoaded>()
          .having((MarketLoaded state) => state.actionError, 'actionError', isNotNull)
          .having(
            (MarketLoaded state) => state.tickRate,
            'tickRate',
            MarketLimits.defaultTickRate,
          ),
    ],
  );

  blocTest<MarketBloc, MarketState>(
    'the stress button jumps to the stress rate and back',
    build: build,
    act: (MarketBloc bloc) async {
      bloc.add(const MarketStarted());
      await Future<void>.delayed(Duration.zero);
      bloc.add(const MarketStressToggled());
      await Future<void>.delayed(Duration.zero);
      bloc.add(const MarketStressToggled());
    },
    skip: 2,
    expect: () => <Matcher>[
      isA<MarketLoaded>().having(
        (MarketLoaded state) => state.tickRate,
        'stress',
        MarketLimits.stressTickRate,
      ),
      isA<MarketLoaded>().having(
        (MarketLoaded state) => state.tickRate,
        'back to default',
        MarketLimits.defaultTickRate,
      ),
    ],
  );

  test('a symbol stream is created once and reused', () async {
    final bloc = build();
    addTearDown(bloc.close);

    bloc.quoteStream('TCS');
    bloc.quoteStream('TCS');

    verify(() => watchQuote(any())).called(1);
  });
}
