// dartz helpers (left/right) infer their type from the expect matcher context,
// which the analyzer cannot see through in tests.
// ignore_for_file: inference_failure_on_function_invocation
import 'package:dartz/dartz.dart' show left;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trading_app/core/entities/money.dart';
import 'package:trading_app/core/error/failures.dart';
import 'package:trading_app/features/portfolio/data/datasources/shared_preferences_portfolio_local_data_source.dart';
import 'package:trading_app/features/portfolio/data/repositories/portfolio_repository_impl.dart';
import 'package:trading_app/features/portfolio/domain/entities/holding.dart';
import 'package:trading_app/features/portfolio/domain/entities/trade_order.dart';
import 'package:trading_app/features/portfolio/domain/entities/wallet.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences preferences;

  Future<PortfolioRepositoryImpl> newRepository() async =>
      PortfolioRepositoryImpl(SharedPreferencesPortfolioLocalDataSource(preferences));

  TradeOrder order({
    String symbol = 'TCS',
    OrderSide side = OrderSide.buy,
    int quantity = 10,
    int pricePaise = 410000,
    String id = 'order-1',
  }) =>
      TradeOrder(
        id: id,
        symbol: symbol,
        side: side,
        quantity: quantity,
        price: Money.fromPaise(pricePaise),
        executedAt: DateTime(2026, 12, 9, 18, 30),
      );

  Future<Wallet> walletOf(PortfolioRepositoryImpl repository) async {
    final result = await repository.getWallet();
    return result.fold((failure) => throw failure, (wallet) => wallet);
  }

  Future<List<Holding>> holdingsOf(PortfolioRepositoryImpl repository) async {
    final result = await repository.getHoldings();
    return result.fold((failure) => throw failure, (holdings) => holdings);
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    preferences = await SharedPreferences.getInstance();
  });

  test('a fresh portfolio starts with ten lakh rupees and nothing else', () async {
    final repository = await newRepository();

    expect((await walletOf(repository)).balance.paise, 100000000);
    expect(await holdingsOf(repository), isEmpty);
    expect((await repository.getOrders()).fold((f) => throw f, (o) => o), isEmpty);
  });

  test('a buy debits the wallet, adds a holding and records the order', () async {
    final repository = await newRepository();

    final result = await repository.executeOrder(order());

    expect(result.isRight(), isTrue);
    expect((await walletOf(repository)).balance.paise, 100000000 - 4100000);
    final holdings = await holdingsOf(repository);
    expect(holdings.single.symbol, 'TCS');
    expect(holdings.single.quantity, 10);
    expect(holdings.single.investedValue.paise, 4100000);
    final orders = (await repository.getOrders()).fold((f) => throw f, (o) => o);
    expect(orders.single.id, 'order-1');
  });

  test('a second buy of the same symbol adds to the holding', () async {
    final repository = await newRepository();
    await repository.executeOrder(order());
    await repository.executeOrder(order(id: 'order-2', quantity: 5, pricePaise: 400000));

    final holdings = await holdingsOf(repository);
    expect(holdings, hasLength(1));
    expect(holdings.single.quantity, 15);
    expect(holdings.single.investedValue.paise, 4100000 + 2000000);
  });

  test('a sell credits the wallet and reduces the holding', () async {
    final repository = await newRepository();
    await repository.executeOrder(order());

    final result = await repository.executeOrder(
      order(id: 'order-2', side: OrderSide.sell, quantity: 4, pricePaise: 420000),
    );

    expect(result.isRight(), isTrue);
    expect((await walletOf(repository)).balance.paise, 100000000 - 4100000 + 1680000);
    final holdings = await holdingsOf(repository);
    expect(holdings.single.quantity, 6);
    expect(holdings.single.investedValue.paise, 2460000);
  });

  test('selling everything removes the holding', () async {
    final repository = await newRepository();
    await repository.executeOrder(order());

    await repository.executeOrder(
      order(id: 'order-2', side: OrderSide.sell, quantity: 10, pricePaise: 410000),
    );

    expect(await holdingsOf(repository), isEmpty);
  });

  test('a buy beyond the balance is refused and changes nothing', () async {
    final repository = await newRepository();

    final result = await repository.executeOrder(order(quantity: 1000));

    expect(
      result,
      left(const InsufficientBalanceFailure(
        requiredAmount: Money.fromPaise(410000000),
        availableBalance: Money.fromPaise(100000000),
      )),
    );
    expect((await walletOf(repository)).balance.paise, 100000000);
    expect(await holdingsOf(repository), isEmpty);
  });

  test('a sell beyond the holding is refused and changes nothing', () async {
    final repository = await newRepository();
    await repository.executeOrder(order());

    final result = await repository.executeOrder(
      order(id: 'order-2', side: OrderSide.sell, quantity: 11),
    );

    expect(
      result,
      left(const InsufficientHoldingsFailure(
        symbol: 'TCS',
        requestedQuantity: 11,
        heldQuantity: 10,
      )),
    );
    expect((await holdingsOf(repository)).single.quantity, 10);
  });

  test('the portfolio survives a restart', () async {
    final first = await newRepository();
    await first.executeOrder(order());

    final second = await newRepository();

    expect((await walletOf(second)).balance.paise, 100000000 - 4100000);
    expect((await holdingsOf(second)).single.quantity, 10);
    expect((await second.getOrders()).fold((f) => throw f, (o) => o), hasLength(1));
  });

  test('an unknown order id is reported as missing', () async {
    final repository = await newRepository();

    expect(await repository.getOrderById('nope'), left(const OrderNotFoundFailure('nope')));
  });

  test('a known order id returns the order', () async {
    final repository = await newRepository();
    await repository.executeOrder(order());

    final result = await repository.getOrderById('order-1');

    result.fold(
      (failure) => fail('expected a right, got $failure'),
      (found) => expect(found.symbol, 'TCS'),
    );
  });

  test('watchWallet emits the new balance after a trade', () async {
    final repository = await newRepository();
    await walletOf(repository);
    final emissions = <int>[];
    final subscription = repository.watchWallet().listen((wallet) => emissions.add(wallet.balance.paise));
    await Future<void>.delayed(Duration.zero);

    await repository.executeOrder(order());
    await Future<void>.delayed(Duration.zero);

    expect(emissions.first, 100000000);
    expect(emissions.last, 100000000 - 4100000);
    await subscription.cancel();
  });

  test('undecodable stored data becomes a CacheFailure', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{'portfolio_v1': '{"wallet": 5}'});
    preferences = await SharedPreferences.getInstance();
    final repository = await newRepository();

    expect(await repository.getWallet(), left(const CacheFailure()));
  });
}
