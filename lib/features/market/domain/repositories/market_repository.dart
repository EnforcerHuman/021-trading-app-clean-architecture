import 'package:dartz/dartz.dart' show Either;

import '../../../../core/entities/money.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/unit.dart';
import '../entities/quote.dart';
import '../entities/stock.dart';

/// The single source of price data for the whole app.
///
/// Every screen reads prices through this contract, so a watchlist row, a
/// holding and an open ticket for the same symbol always show the same number.
abstract class MarketRepository {
  /// The stocks the feed carries, in display order.
  Future<Either<Failure, List<Stock>>> getStocks();

  /// Live quotes for [symbol], starting with the current quote.
  ///
  /// The returned stream supports several listeners, so a symbol that appears
  /// in two watchlists feeds both rows from the same tick.
  Stream<Quote> watchQuote(String symbol);

  /// The price an order would execute at right now.
  Future<Either<Failure, Money>> getLastTradedPrice(String symbol);

  /// Ticks per second the feed currently emits across all symbols.
  Future<Either<Failure, int>> getTickRate();

  /// Emits whenever the tick rate changes.
  Stream<int> watchTickRate();

  /// Changes the tick rate. Rates outside the supported range are rejected.
  Future<Either<Failure, Unit>> setTickRate(int ticksPerSecond);

  /// Starts the feed. Calling it more than once has no extra effect.
  void start();
}
