import 'package:dartz/dartz.dart' show Either;

import '../../../../core/error/failures.dart';
import '../../../../core/utils/unit.dart';
import '../entities/holding.dart';
import '../entities/trade_order.dart';
import '../entities/wallet.dart';

/// The single store for cash, holdings and order history.
///
/// Wallet, holdings and orders live behind one contract because a trade changes
/// all three at once and they have to stay consistent across a restart.
abstract class PortfolioRepository {
  /// The current cash balance.
  Future<Either<Failure, Wallet>> getWallet();

  /// Emits the wallet whenever it changes.
  Stream<Wallet> watchWallet();

  /// The shares currently held.
  Future<Either<Failure, List<Holding>>> getHoldings();

  /// Emits the holdings whenever they change.
  Stream<List<Holding>> watchHoldings();

  /// Every filled order, newest first.
  Future<Either<Failure, List<TradeOrder>>> getOrders();

  /// Emits the order list whenever it changes.
  Stream<List<TradeOrder>> watchOrders();

  /// One order by id, used by the confirmation screen.
  Future<Either<Failure, TradeOrder>> getOrderById(String orderId);

  /// Applies [order] to the wallet, holdings and history, then persists it.
  ///
  /// Returns `InsufficientBalanceFailure` or `InsufficientHoldingsFailure` if
  /// the trade no longer fits, which can happen if the balance changed while
  /// the ticket was open.
  Future<Either<Failure, Unit>> executeOrder(TradeOrder order);
}
