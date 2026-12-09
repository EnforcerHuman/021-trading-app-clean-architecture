// dartz helpers (left/right) infer their type from the expect matcher context,
// which the analyzer cannot see through in tests.
// ignore_for_file: inference_failure_on_function_invocation
import 'package:dartz/dartz.dart' show left, right;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:trading_app/core/entities/money.dart';
import 'package:trading_app/core/error/failures.dart';
import 'package:trading_app/core/utils/clock.dart';
import 'package:trading_app/core/utils/id_generator.dart';
import 'package:trading_app/core/utils/unit.dart';
import 'package:trading_app/features/market/domain/repositories/market_repository.dart';
import 'package:trading_app/features/portfolio/domain/entities/holding.dart';
import 'package:trading_app/features/portfolio/domain/entities/holdings_summary.dart';
import 'package:trading_app/features/portfolio/domain/entities/position.dart';
import 'package:trading_app/features/portfolio/domain/entities/trade_order.dart';
import 'package:trading_app/features/portfolio/domain/entities/wallet.dart';
import 'package:trading_app/features/portfolio/domain/repositories/portfolio_repository.dart';
import 'package:trading_app/features/portfolio/domain/usecases/place_order.dart';
import 'package:trading_app/features/portfolio/domain/usecases/validate_order_quantity.dart';

class _MockPortfolioRepository extends Mock implements PortfolioRepository {}

class _MockMarketRepository extends Mock implements MarketRepository {}

class _MockIdGenerator extends Mock implements IdGenerator {}

class _MockClock extends Mock implements Clock {}

void main() {
  setUpAll(() => registerFallbackValue(
        TradeOrder(
          id: 'fallback',
          symbol: 'TCS',
          side: OrderSide.buy,
          quantity: 1,
          price: const Money.fromPaise(1),
          executedAt: DateTime(2026),
        ),
      ));

  group('ValidateOrderQuantity', () {
    const useCase = ValidateOrderQuantity();

    Future<void> expectFailure(String text, InvalidInputReason reason) async {
      final result = await useCase(ValidateOrderQuantityParams(quantityText: text));
      expect(result, left(InvalidInputFailure(reason)), reason: 'input "$text"');
    }

    test('accepts a whole positive number and trims spaces', () async {
      expect(await useCase(const ValidateOrderQuantityParams(quantityText: ' 25 ')), right(25));
      expect(await useCase(const ValidateOrderQuantityParams(quantityText: '1')), right(1));
    });

    test('rejects an empty field', () => expectFailure('   ', InvalidInputReason.emptyQuantity));

    test('rejects a negative number',
        () => expectFailure('-3', InvalidInputReason.negativeQuantity));

    test('rejects a fractional number',
        () => expectFailure('2.5', InvalidInputReason.fractionalQuantity));

    test('rejects text that is not a number',
        () => expectFailure('ten', InvalidInputReason.notANumber));

    test('rejects zero', () => expectFailure('0', InvalidInputReason.zeroQuantity));

    test('rejects an absurdly large order',
        () => expectFailure('1000001', InvalidInputReason.quantityTooLarge));
  });

  group('PlaceOrder', () {
    late _MockPortfolioRepository portfolio;
    late _MockMarketRepository market;
    late _MockIdGenerator idGenerator;
    late _MockClock clock;
    late PlaceOrder placeOrder;

    final executedAt = DateTime(2026, 12, 9, 18, 30);

    setUp(() {
      portfolio = _MockPortfolioRepository();
      market = _MockMarketRepository();
      idGenerator = _MockIdGenerator();
      clock = _MockClock();
      placeOrder = PlaceOrder(
        const ValidateOrderQuantity(),
        portfolio,
        market,
        idGenerator,
        clock,
      );

      when(() => idGenerator.next()).thenReturn('order-1');
      when(() => clock.now()).thenReturn(executedAt);
      when(() => portfolio.executeOrder(any())).thenAnswer((_) async => right(const Unit()));
    });

    void priceIs(int paise) {
      when(() => market.getLastTradedPrice(any()))
          .thenAnswer((_) async => right(Money.fromPaise(paise)));
    }

    test('buys at the price at submission time', () async {
      priceIs(410000);
      when(() => portfolio.getWallet())
          .thenAnswer((_) async => right(const Wallet(balance: Money.fromPaise(100000000))));

      final result = await placeOrder(
        const PlaceOrderParams(symbol: 'TCS', side: OrderSide.buy, quantityText: '3'),
      );

      final captured =
          verify(() => portfolio.executeOrder(captureAny())).captured.single as TradeOrder;
      expect(captured.id, 'order-1');
      expect(captured.symbol, 'TCS');
      expect(captured.quantity, 3);
      expect(captured.price.paise, 410000);
      expect(captured.value.paise, 1230000);
      expect(captured.executedAt, executedAt);
      result.fold(
        (failure) => fail('expected a right, got $failure'),
        (order) => expect(order, captured),
      );
    });

    test('refuses a buy that costs more than the wallet holds', () async {
      priceIs(410000);
      when(() => portfolio.getWallet())
          .thenAnswer((_) async => right(const Wallet(balance: Money.fromPaise(1000000))));

      final result = await placeOrder(
        const PlaceOrderParams(symbol: 'TCS', side: OrderSide.buy, quantityText: '3'),
      );

      expect(
        result,
        left(const InsufficientBalanceFailure(
          requiredAmount: Money.fromPaise(1230000),
          availableBalance: Money.fromPaise(1000000),
        )),
      );
      verifyNever(() => portfolio.executeOrder(any()));
    });

    test('sells held shares', () async {
      priceIs(410000);
      when(() => portfolio.getHoldings()).thenAnswer(
        (_) async => right(<Holding>[
          const Holding(symbol: 'TCS', quantity: 10, investedValue: Money.fromPaise(4000000)),
        ]),
      );

      final result = await placeOrder(
        const PlaceOrderParams(symbol: 'TCS', side: OrderSide.sell, quantityText: '4'),
      );

      result.fold(
        (failure) => fail('expected a right, got $failure'),
        (order) => expect(order.side, OrderSide.sell),
      );
    });

    test('refuses to sell more than is held', () async {
      priceIs(410000);
      when(() => portfolio.getHoldings()).thenAnswer(
        (_) async => right(<Holding>[
          const Holding(symbol: 'TCS', quantity: 2, investedValue: Money.fromPaise(800000)),
        ]),
      );

      final result = await placeOrder(
        const PlaceOrderParams(symbol: 'TCS', side: OrderSide.sell, quantityText: '5'),
      );

      expect(
        result,
        left(const InsufficientHoldingsFailure(
          symbol: 'TCS',
          requestedQuantity: 5,
          heldQuantity: 2,
        )),
      );
      verifyNever(() => portfolio.executeOrder(any()));
    });

    test('a bad quantity stops before asking for a price', () async {
      final result = await placeOrder(
        const PlaceOrderParams(symbol: 'TCS', side: OrderSide.buy, quantityText: '0'),
      );

      expect(result, left(const InvalidInputFailure(InvalidInputReason.zeroQuantity)));
      verifyNever(() => market.getLastTradedPrice(any()));
    });

    test('passes a price failure through', () async {
      when(() => market.getLastTradedPrice(any()))
          .thenAnswer((_) async => left(const UnknownSymbolFailure('NOPE')));

      final result = await placeOrder(
        const PlaceOrderParams(symbol: 'NOPE', side: OrderSide.buy, quantityText: '1'),
      );

      expect(result, left(const UnknownSymbolFailure('NOPE')));
    });

    test('passes a settlement failure through', () async {
      priceIs(100);
      when(() => portfolio.getWallet())
          .thenAnswer((_) async => right(const Wallet(balance: Money.fromPaise(1000000))));
      when(() => portfolio.executeOrder(any()))
          .thenAnswer((_) async => left(const PersistenceFailure()));

      final result = await placeOrder(
        const PlaceOrderParams(symbol: 'TCS', side: OrderSide.buy, quantityText: '1'),
      );

      expect(result, left(const PersistenceFailure()));
    });
  });

  group('Holding', () {
    test('derives the average cost per share', () {
      const holding = Holding(
        symbol: 'TCS',
        quantity: 4,
        investedValue: Money.fromPaise(1000001),
      );

      expect(holding.averageCost.paise, 250000);
    });

    test('adds a purchase to quantity and cost', () {
      const holding = Holding(symbol: 'TCS', quantity: 2, investedValue: Money.fromPaise(200000));

      final updated = holding.withPurchase(quantity: 3, value: const Money.fromPaise(330000));

      expect(updated.quantity, 5);
      expect(updated.investedValue.paise, 530000);
    });

    test('reduces the cost basis in proportion to the shares sold', () {
      const holding = Holding(
        symbol: 'TCS',
        quantity: 10,
        investedValue: Money.fromPaise(1000000),
      );

      final afterSale = holding.withSale(quantity: 4);

      expect(afterSale.quantity, 6);
      expect(afterSale.investedValue.paise, 600000);
      expect(afterSale.averageCost.paise, 100000);
    });

    test('selling everything leaves no shares and no cost', () {
      const holding = Holding(symbol: 'TCS', quantity: 3, investedValue: Money.fromPaise(300000));

      final afterSale = holding.withSale(quantity: 3);

      expect(afterSale.quantity, 0);
      expect(afterSale.investedValue.isZero, isTrue);
    });
  });

  group('Position and HoldingsSummary', () {
    const holding = Holding(symbol: 'TCS', quantity: 10, investedValue: Money.fromPaise(4000000));
    const position = Position(holding: holding, lastTradedPrice: Money.fromPaise(410000));

    test('values the position at the live price', () {
      expect(position.currentValue.paise, 4100000);
      expect(position.profitLoss.paise, 100000);
      expect(position.profitLossBasisPoints, 250);
    });

    test('adds positions into a portfolio total', () {
      const other = Position(
        holding: Holding(symbol: 'INFY', quantity: 5, investedValue: Money.fromPaise(900000)),
        lastTradedPrice: Money.fromPaise(170000),
      );

      final summary = HoldingsSummary.fromPositions(<Position>[position, other]);

      expect(summary.investedValue.paise, 4900000);
      expect(summary.currentValue.paise, 4950000);
      expect(summary.profitLoss.paise, 50000);
    });

    test('an empty portfolio totals to zero', () {
      final summary = HoldingsSummary.fromPositions(const <Position>[]);

      expect(summary.investedValue.isZero, isTrue);
      expect(summary.currentValue.isZero, isTrue);
      expect(summary.profitLossBasisPoints, 0);
    });
  });
}
