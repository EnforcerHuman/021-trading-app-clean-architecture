import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart' show left, right;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:trading_app/core/entities/money.dart';
import 'package:trading_app/core/entities/price_direction.dart';
import 'package:trading_app/core/error/failures.dart';
import 'package:trading_app/core/usecases/usecase.dart';
import 'package:trading_app/features/market/domain/entities/quote.dart';
import 'package:trading_app/features/market/domain/usecases/watch_quote.dart';
import 'package:trading_app/features/portfolio/domain/entities/trade_order.dart';
import 'package:trading_app/features/portfolio/domain/entities/wallet.dart';
import 'package:trading_app/features/portfolio/domain/usecases/get_wallet.dart';
import 'package:trading_app/features/portfolio/domain/usecases/place_order.dart';
import 'package:trading_app/features/portfolio/domain/usecases/validate_order_quantity.dart';
import 'package:trading_app/features/portfolio/domain/usecases/watch_wallet.dart';
import 'package:trading_app/features/portfolio/presentation/bloc/ticket_bloc.dart';
import 'package:trading_app/features/portfolio/presentation/bloc/ticket_event.dart';
import 'package:trading_app/features/portfolio/presentation/bloc/ticket_state.dart';

class _MockWatchQuote extends Mock implements WatchQuote {}

class _MockGetWallet extends Mock implements GetWallet {}

class _MockWatchWallet extends Mock implements WatchWallet {}

class _MockPlaceOrder extends Mock implements PlaceOrder {}

void main() {
  late _MockWatchQuote watchQuote;
  late _MockGetWallet getWallet;
  late _MockWatchWallet watchWallet;
  late _MockPlaceOrder placeOrder;

  const quote = Quote(
    symbol: 'TCS',
    lastTradedPrice: Money.fromPaise(410000),
    previousClose: Money.fromPaise(405000),
    direction: PriceDirection.up,
  );
  final order = TradeOrder(
    id: 'order-1',
    symbol: 'TCS',
    side: OrderSide.buy,
    quantity: 3,
    price: const Money.fromPaise(410000),
    executedAt: DateTime(2026, 12, 9),
  );

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const WatchQuoteParams(symbol: 'TCS'));
    registerFallbackValue(
      const PlaceOrderParams(symbol: 'TCS', side: OrderSide.buy, quantityText: '1'),
    );
  });

  setUp(() {
    watchQuote = _MockWatchQuote();
    getWallet = _MockGetWallet();
    watchWallet = _MockWatchWallet();
    placeOrder = _MockPlaceOrder();

    when(() => getWallet(any())).thenAnswer(
      (_) async => right(const Wallet(balance: Money.fromPaise(100000000))),
    );
    when(() => watchQuote(any())).thenAnswer((_) => Stream<Quote>.value(quote));
    when(() => watchWallet(any())).thenAnswer((_) => const Stream<Wallet>.empty());
    when(() => placeOrder(any())).thenAnswer((_) async => right(order));
  });

  TicketBloc build() =>
      TicketBloc(watchQuote, getWallet, watchWallet, const ValidateOrderQuantity(), placeOrder);

  blocTest<TicketBloc, TicketState>(
    'opening the ticket loads the balance and starts following the price',
    build: build,
    act: (TicketBloc bloc) => bloc.add(const TicketStarted(symbol: 'TCS')),
    expect: () => <Matcher>[
      isA<TicketLoading>(),
      isA<TicketReady>()
          .having((TicketReady state) => state.symbol, 'symbol', 'TCS')
          .having((TicketReady state) => state.side, 'side', OrderSide.buy)
          .having(
            (TicketReady state) => state.walletBalance?.paise,
            'walletBalance',
            100000000,
          ),
      isA<TicketReady>().having(
        (TicketReady state) => state.lastTradedPrice?.paise,
        'lastTradedPrice',
        410000,
      ),
    ],
  );

  blocTest<TicketBloc, TicketState>(
    'a wallet failure becomes a message instead of a ticket',
    build: build,
    setUp: () => when(() => getWallet(any()))
        .thenAnswer((_) async => left(const PersistenceFailure())),
    act: (TicketBloc bloc) => bloc.add(const TicketStarted(symbol: 'TCS')),
    expect: () => <Matcher>[isA<TicketLoading>(), isA<TicketFailure>()],
  );

  blocTest<TicketBloc, TicketState>(
    'typing a quantity shows the order value at the live price',
    build: build,
    act: (TicketBloc bloc) async {
      bloc.add(const TicketStarted(symbol: 'TCS'));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const TicketQuantityChanged('3'));
    },
    verify: (TicketBloc bloc) {
      final state = bloc.state as TicketReady;
      expect(state.orderValue.paise, 1230000);
      expect(state.quantityError, isNull);
      expect(state.canSubmit, isTrue);
    },
  );

  blocTest<TicketBloc, TicketState>(
    'a bad quantity shows an inline error and blocks submit',
    build: build,
    act: (TicketBloc bloc) async {
      bloc.add(const TicketStarted(symbol: 'TCS'));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const TicketQuantityChanged('0'));
    },
    verify: (TicketBloc bloc) {
      final state = bloc.state as TicketReady;
      expect(state.quantityError, isNotNull);
      expect(state.canSubmit, isFalse);
    },
  );

  blocTest<TicketBloc, TicketState>(
    'a tick moves the order value while the ticket is open',
    build: build,
    act: (TicketBloc bloc) async {
      bloc.add(const TicketStarted(symbol: 'TCS'));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const TicketQuantityChanged('2'));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const TicketQuoteUpdated(
        Quote(
          symbol: 'TCS',
          lastTradedPrice: Money.fromPaise(420000),
          previousClose: Money.fromPaise(405000),
          direction: PriceDirection.up,
        ),
      ));
    },
    verify: (TicketBloc bloc) {
      final state = bloc.state as TicketReady;
      expect(state.lastTradedPrice?.paise, 420000);
      expect(state.orderValue.paise, 840000);
    },
  );

  blocTest<TicketBloc, TicketState>(
    'submitting places the order and hands back the filled order',
    build: build,
    act: (TicketBloc bloc) async {
      bloc.add(const TicketStarted(symbol: 'TCS'));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const TicketQuantityChanged('3'));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const TicketSubmitted());
    },
    verify: (TicketBloc bloc) {
      final state = bloc.state;
      expect(state, isA<TicketPlaced>());
      expect((state as TicketPlaced).order.id, 'order-1');
    },
  );

  blocTest<TicketBloc, TicketState>(
    'a refused order keeps the ticket open with the reason',
    build: build,
    setUp: () => when(() => placeOrder(any())).thenAnswer(
      (_) async => left(const InsufficientBalanceFailure(
        requiredAmount: Money.fromPaise(1230000),
        availableBalance: Money.fromPaise(100),
      )),
    ),
    act: (TicketBloc bloc) async {
      bloc.add(const TicketStarted(symbol: 'TCS'));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const TicketQuantityChanged('3'));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const TicketSubmitted());
    },
    verify: (TicketBloc bloc) {
      final state = bloc.state as TicketReady;
      expect(state.submitError, isNotNull);
      expect(state.isSubmitting, isFalse);
    },
  );
}
