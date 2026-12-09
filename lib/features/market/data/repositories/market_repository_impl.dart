import 'package:dartz/dartz.dart' show Either, Left, Right;
import 'package:injectable/injectable.dart';

import '../../../../core/entities/money.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../../../core/utils/unit.dart';
import '../../domain/entities/quote.dart';
import '../../domain/entities/stock.dart';
import '../../domain/market_limits.dart';
import '../../domain/repositories/market_repository.dart';
import '../datasources/market_feed_data_source.dart';

/// [MarketRepository] over the in-memory feed.
///
/// This is the only place that turns feed exceptions into domain failures and
/// the only place that knows the feed is local.
@LazySingleton(as: MarketRepository)
class MarketRepositoryImpl implements MarketRepository {
  /// Creates the repository.
  const MarketRepositoryImpl(this._feed, this._networkInfo);

  final MarketFeedDataSource _feed;
  final NetworkInfo _networkInfo;

  @override
  Future<Either<Failure, List<Stock>>> getStocks() async {
    if (!await _networkInfo.isConnected) return const Left<Failure, List<Stock>>(NetworkFailure());
    return Right<Failure, List<Stock>>(
      _feed.stocks.map((stock) => stock.toEntity()).toList(growable: false),
    );
  }

  @override
  Stream<Quote> watchQuote(String symbol) =>
      _feed.watchQuote(symbol).map((model) => model.toEntity());

  @override
  Future<Either<Failure, Money>> getLastTradedPrice(String symbol) async {
    if (!await _networkInfo.isConnected) return const Left<Failure, Money>(NetworkFailure());
    try {
      return Right<Failure, Money>(Money.fromPaise(_feed.latestQuote(symbol).ltpPaise));
    } on UnknownSymbolException catch (error) {
      return Left<Failure, Money>(UnknownSymbolFailure(error.symbol));
    }
  }

  @override
  Future<Either<Failure, int>> getTickRate() async => Right<Failure, int>(_feed.tickRate);

  @override
  Stream<int> watchTickRate() => _feed.watchTickRate();

  @override
  Future<Either<Failure, Unit>> setTickRate(int ticksPerSecond) async {
    if (ticksPerSecond < MarketLimits.minTickRate || ticksPerSecond > MarketLimits.maxTickRate) {
      return const Left<Failure, Unit>(
        InvalidInputFailure(InvalidInputReason.tickRateOutOfRange),
      );
    }
    _feed.setTickRate(ticksPerSecond);
    return const Right<Failure, Unit>(Unit());
  }

  @override
  void start() => _feed.start();
}
