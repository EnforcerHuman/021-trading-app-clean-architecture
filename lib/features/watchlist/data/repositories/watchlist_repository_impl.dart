import 'package:dartz/dartz.dart' show Either, Left, Right;
import 'package:injectable/injectable.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/unit.dart';
import '../../domain/entities/watchlist.dart';
import '../../domain/repositories/watchlist_repository.dart';
import '../datasources/watchlist_local_data_source.dart';
import '../models/watchlist_model.dart';

/// [WatchlistRepository] over local storage.
///
/// The first read is cached, so a screen that opens, adds three stocks and
/// closes does not hit disk five times; every save refreshes the cache.
@LazySingleton(as: WatchlistRepository)
class WatchlistRepositoryImpl implements WatchlistRepository {
  /// Creates the repository.
  WatchlistRepositoryImpl(this._localDataSource);

  final WatchlistLocalDataSource _localDataSource;
  List<Watchlist>? _cache;

  @override
  Future<Either<Failure, List<Watchlist>>> getWatchlists() async {
    final cached = _cache;
    if (cached != null) return Right<Failure, List<Watchlist>>(cached);
    try {
      final models = await _localDataSource.read();
      final watchlists = List<Watchlist>.unmodifiable(
        models.map((WatchlistModel model) => model.toEntity()),
      );
      _cache = watchlists;
      return Right<Failure, List<Watchlist>>(watchlists);
    } on CacheException {
      return const Left<Failure, List<Watchlist>>(CacheFailure());
    } on PersistenceException {
      return const Left<Failure, List<Watchlist>>(PersistenceFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> saveWatchlists(List<Watchlist> watchlists) async {
    try {
      await _localDataSource.write(
        watchlists.map(WatchlistModel.fromEntity).toList(growable: false),
      );
      _cache = List<Watchlist>.unmodifiable(watchlists);
      return const Right<Failure, Unit>(Unit());
    } on PersistenceException {
      return const Left<Failure, Unit>(PersistenceFailure());
    }
  }
}
