import 'package:dartz/dartz.dart' show Either, Left, Right;
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../../core/utils/either_extensions.dart';
import '../entities/watchlist.dart';
import '../repositories/watchlist_repository.dart';

/// Parameters for [RemoveStockFromWatchlist].
class RemoveStockFromWatchlistParams extends Equatable {
  /// Creates the parameters.
  const RemoveStockFromWatchlistParams({required this.watchlistId, required this.symbol});

  /// Watchlist to remove from.
  final String watchlistId;

  /// Symbol to remove.
  final String symbol;

  @override
  List<Object?> get props => <Object?>[watchlistId, symbol];
}

/// Removes a stock from a watchlist. The stock itself is untouched elsewhere.
@injectable
class RemoveStockFromWatchlist implements UseCase<List<Watchlist>, RemoveStockFromWatchlistParams> {
  /// Creates the use case.
  const RemoveStockFromWatchlist(this._repository);

  final WatchlistRepository _repository;

  @override
  Future<Either<Failure, List<Watchlist>>> call(RemoveStockFromWatchlistParams params) async {
    final current = await _repository.getWatchlists();
    final readFailure = current.leftOrNull;
    if (readFailure != null) return Left(readFailure);

    final watchlists = current.rightOrNull ?? const <Watchlist>[];
    final index = watchlists.indexWhere((Watchlist item) => item.id == params.watchlistId);
    if (index < 0) return Left(WatchlistNotFoundFailure(params.watchlistId));

    final updated = <Watchlist>[...watchlists];
    updated[index] = updated[index].withoutSymbol(params.symbol);

    final saved = await _repository.saveWatchlists(updated);
    final saveFailure = saved.leftOrNull;
    if (saveFailure != null) return Left(saveFailure);

    return Right(List<Watchlist>.unmodifiable(updated));
  }
}
