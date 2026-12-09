import 'package:dartz/dartz.dart' show Either, Left, Right;
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../../core/utils/either_extensions.dart';
import '../entities/watchlist.dart';
import '../repositories/watchlist_repository.dart';

/// Parameters for [ReorderWatchlistStocks].
class ReorderWatchlistStocksParams extends Equatable {
  /// Creates the parameters.
  const ReorderWatchlistStocksParams({
    required this.watchlistId,
    required this.oldIndex,
    required this.newIndex,
  });

  /// Watchlist being reordered.
  final String watchlistId;

  /// Index the row was dragged from.
  final int oldIndex;

  /// Index the row was dropped at, as reported by `ReorderableListView`.
  final int newIndex;

  @override
  List<Object?> get props => <Object?>[watchlistId, oldIndex, newIndex];
}

/// Moves one stock inside a watchlist.
///
/// `ReorderableListView` reports a drop index that counts the dragged row while
/// it is still in the list, so a downward move has to step back by one; that
/// correction lives here rather than in the widget.
@injectable
class ReorderWatchlistStocks implements UseCase<List<Watchlist>, ReorderWatchlistStocksParams> {
  /// Creates the use case.
  const ReorderWatchlistStocks(this._repository);

  final WatchlistRepository _repository;

  @override
  Future<Either<Failure, List<Watchlist>>> call(ReorderWatchlistStocksParams params) async {
    final current = await _repository.getWatchlists();
    final readFailure = current.leftOrNull;
    if (readFailure != null) return Left(readFailure);

    final watchlists = current.rightOrNull ?? const <Watchlist>[];
    final index = watchlists.indexWhere((Watchlist item) => item.id == params.watchlistId);
    if (index < 0) return Left(WatchlistNotFoundFailure(params.watchlistId));

    final watchlist = watchlists[index];
    var target = params.newIndex;
    if (target > params.oldIndex) target -= 1;
    final isInRange = params.oldIndex >= 0 &&
        params.oldIndex < watchlist.symbols.length &&
        target >= 0 &&
        target < watchlist.symbols.length;
    if (!isInRange || target == params.oldIndex) {
      return Right(List<Watchlist>.unmodifiable(watchlists));
    }

    final updated = <Watchlist>[...watchlists];
    updated[index] = watchlist.withSymbolMoved(from: params.oldIndex, to: target);

    final saved = await _repository.saveWatchlists(updated);
    final saveFailure = saved.leftOrNull;
    if (saveFailure != null) return Left(saveFailure);

    return Right(List<Watchlist>.unmodifiable(updated));
  }
}
