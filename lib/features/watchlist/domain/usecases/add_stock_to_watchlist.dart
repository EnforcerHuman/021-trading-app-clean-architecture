import 'package:dartz/dartz.dart' show Either, Left, Right;
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../../core/utils/either_extensions.dart';
import '../entities/watchlist.dart';
import '../repositories/watchlist_repository.dart';

/// Parameters for [AddStockToWatchlist].
class AddStockToWatchlistParams extends Equatable {
  /// Creates the parameters.
  const AddStockToWatchlistParams({required this.watchlistId, required this.symbol});

  /// Watchlist to add to.
  final String watchlistId;

  /// Symbol to add.
  final String symbol;

  @override
  List<Object?> get props => <Object?>[watchlistId, symbol];
}

/// Adds a stock to the end of a watchlist.
///
/// Adding a stock that is already there is a no-op rather than an error: the
/// person asked for the stock to be in the list and it is.
@injectable
class AddStockToWatchlist implements UseCase<List<Watchlist>, AddStockToWatchlistParams> {
  /// Creates the use case.
  const AddStockToWatchlist(this._repository);

  final WatchlistRepository _repository;

  @override
  Future<Either<Failure, List<Watchlist>>> call(AddStockToWatchlistParams params) async {
    final current = await _repository.getWatchlists();
    final readFailure = current.leftOrNull;
    if (readFailure != null) return Left(readFailure);

    final watchlists = current.rightOrNull ?? const <Watchlist>[];
    final index = watchlists.indexWhere((Watchlist item) => item.id == params.watchlistId);
    if (index < 0) return Left(WatchlistNotFoundFailure(params.watchlistId));
    if (watchlists[index].contains(params.symbol)) {
      return Right(List<Watchlist>.unmodifiable(watchlists));
    }

    final updated = <Watchlist>[...watchlists];
    updated[index] = updated[index].withSymbol(params.symbol);

    final saved = await _repository.saveWatchlists(updated);
    final saveFailure = saved.leftOrNull;
    if (saveFailure != null) return Left(saveFailure);

    return Right(List<Watchlist>.unmodifiable(updated));
  }
}
