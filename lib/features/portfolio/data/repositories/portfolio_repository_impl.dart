import 'dart:async';

import 'package:dartz/dartz.dart' show Either, Left, Right;
import 'package:injectable/injectable.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/either_extensions.dart';
import '../../../../core/utils/unit.dart';
import '../../domain/entities/holding.dart';
import '../../domain/entities/trade_order.dart';
import '../../domain/entities/wallet.dart';
import '../../domain/repositories/portfolio_repository.dart';
import '../datasources/portfolio_local_data_source.dart';
import '../models/holding_model.dart';
import '../models/order_model.dart';
import '../models/portfolio_snapshot_model.dart';
import '../models/wallet_model.dart';

/// [PortfolioRepository] over a single stored document.
///
/// The whole portfolio is held in memory after the first read and written back
/// as one document on every trade, so a buy updates the wallet, the holding and
/// the history together or not at all. Changes are published on three broadcast
/// streams, one per entity, so a screen only wakes for the data it shows.
@LazySingleton(as: PortfolioRepository)
class PortfolioRepositoryImpl implements PortfolioRepository {
  /// Creates the repository.
  PortfolioRepositoryImpl(this._localDataSource);

  final PortfolioLocalDataSource _localDataSource;

  final StreamController<Wallet> _walletUpdates = StreamController<Wallet>.broadcast();
  final StreamController<List<Holding>> _holdingUpdates =
      StreamController<List<Holding>>.broadcast();
  final StreamController<List<TradeOrder>> _orderUpdates =
      StreamController<List<TradeOrder>>.broadcast();

  PortfolioSnapshotModel? _snapshot;
  Future<Either<Failure, PortfolioSnapshotModel>>? _pendingLoad;

  @override
  Future<Either<Failure, Wallet>> getWallet() async {
    final loaded = await _ensureLoaded();
    final failure = loaded.leftOrNull;
    if (failure != null) return Left(failure);
    return Right(loaded.rightOrNull!.wallet.toEntity());
  }

  @override
  Stream<Wallet> watchWallet() =>
      _seeded(_walletUpdates, () => _snapshot?.wallet.toEntity());

  @override
  Future<Either<Failure, List<Holding>>> getHoldings() async {
    final loaded = await _ensureLoaded();
    final failure = loaded.leftOrNull;
    if (failure != null) return Left(failure);
    return Right(_holdingsOf(loaded.rightOrNull!));
  }

  @override
  Stream<List<Holding>> watchHoldings() =>
      _seeded(_holdingUpdates, () => _snapshot == null ? null : _holdingsOf(_snapshot!));

  @override
  Future<Either<Failure, List<TradeOrder>>> getOrders() async {
    final loaded = await _ensureLoaded();
    final failure = loaded.leftOrNull;
    if (failure != null) return Left(failure);
    return Right(_ordersOf(loaded.rightOrNull!));
  }

  @override
  Stream<List<TradeOrder>> watchOrders() =>
      _seeded(_orderUpdates, () => _snapshot == null ? null : _ordersOf(_snapshot!));

  @override
  Future<Either<Failure, TradeOrder>> getOrderById(String orderId) async {
    final loaded = await _ensureLoaded();
    final failure = loaded.leftOrNull;
    if (failure != null) return Left(failure);
    for (final model in loaded.rightOrNull!.orders) {
      if (model.id == orderId) return Right(model.toEntity());
    }
    return Left(OrderNotFoundFailure(orderId));
  }

  @override
  Future<Either<Failure, Unit>> executeOrder(TradeOrder order) async {
    final loaded = await _ensureLoaded();
    final failure = loaded.leftOrNull;
    if (failure != null) return Left(failure);
    final snapshot = loaded.rightOrNull!;

    final holdings = <Holding>[..._holdingsOf(snapshot)];
    final index = holdings.indexWhere((Holding item) => item.symbol == order.symbol);
    final holding = index >= 0 ? holdings[index] : null;

    var balance = snapshot.wallet.toEntity().balance;
    if (order.side == OrderSide.buy) {
      if (!balance.isAtLeast(order.value)) {
        return Left(
          InsufficientBalanceFailure(
            requiredAmount: order.value,
            availableBalance: balance,
          ),
        );
      }
      balance = balance - order.value;
      final updated = holding == null
          ? Holding(symbol: order.symbol, quantity: order.quantity, investedValue: order.value)
          : holding.withPurchase(quantity: order.quantity, value: order.value);
      if (index >= 0) {
        holdings[index] = updated;
      } else {
        holdings.add(updated);
      }
    } else {
      final held = holding?.quantity ?? 0;
      if (order.quantity > held) {
        return Left(
          InsufficientHoldingsFailure(
            symbol: order.symbol,
            requestedQuantity: order.quantity,
            heldQuantity: held,
          ),
        );
      }
      balance = balance + order.value;
      final updated = holding!.withSale(quantity: order.quantity);
      if (updated.quantity == 0) {
        holdings.removeAt(index);
      } else {
        holdings[index] = updated;
      }
    }

    final next = PortfolioSnapshotModel(
      wallet: WalletModel(balancePaise: balance.paise),
      holdings: holdings.map(HoldingModel.fromEntity).toList(growable: false),
      orders: <OrderModel>[OrderModel.fromEntity(order), ...snapshot.orders],
    );

    try {
      await _localDataSource.write(next);
    } on PersistenceException {
      return const Left(PersistenceFailure());
    }
    _publish(next);
    return const Right(Unit());
  }

  Future<Either<Failure, PortfolioSnapshotModel>> _ensureLoaded() {
    final snapshot = _snapshot;
    if (snapshot != null) return Future<Either<Failure, PortfolioSnapshotModel>>.value(Right(snapshot));
    return _pendingLoad ??= _read();
  }

  Future<Either<Failure, PortfolioSnapshotModel>> _read() async {
    try {
      final snapshot = await _localDataSource.read();
      _snapshot = snapshot;
      return Right(snapshot);
    } on CacheException {
      return const Left(CacheFailure());
    } on PersistenceException {
      return const Left(PersistenceFailure());
    } finally {
      _pendingLoad = null;
    }
  }

  void _publish(PortfolioSnapshotModel snapshot) {
    _snapshot = snapshot;
    _walletUpdates.add(snapshot.wallet.toEntity());
    _holdingUpdates.add(_holdingsOf(snapshot));
    _orderUpdates.add(_ordersOf(snapshot));
  }

  /// A broadcast stream of [updates], seeded with the current value when the
  /// portfolio is already loaded.
  Stream<T> _seeded<T>(StreamController<T> updates, T? Function() current) =>
      Stream<T>.multi((MultiStreamController<T> controller) {
        final seed = current();
        if (seed != null) controller.add(seed);
        final subscription = updates.stream.listen(
          controller.add,
          onError: controller.addError,
          onDone: controller.close,
        );
        controller.onCancel = subscription.cancel;
      });

  List<Holding> _holdingsOf(PortfolioSnapshotModel snapshot) => List<Holding>.unmodifiable(
        snapshot.holdings.map((HoldingModel model) => model.toEntity()),
      );

  List<TradeOrder> _ordersOf(PortfolioSnapshotModel snapshot) => List<TradeOrder>.unmodifiable(
        snapshot.orders.map((OrderModel model) => model.toEntity()),
      );
}
