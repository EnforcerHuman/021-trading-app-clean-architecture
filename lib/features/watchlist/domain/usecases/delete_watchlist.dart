import 'package:dartz/dartz.dart' show Either, Left, Right;
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../../core/utils/either_extensions.dart';
import '../entities/watchlist.dart';
import '../repositories/watchlist_repository.dart';

/// Parameters for [DeleteWatchlist].
class DeleteWatchlistParams extends Equatable {
  /// Creates the parameters.
  const DeleteWatchlistParams({required this.watchlistId});

  /// Watchlist to delete.
  final String watchlistId;

  @override
  List<Object?> get props => <Object?>[watchlistId];
}

/// Removes one watchlist and everything in it.
@injectable
class DeleteWatchlist implements UseCase<List<Watchlist>, DeleteWatchlistParams> {
  /// Creates the use case.
  const DeleteWatchlist(this._repository);

  final WatchlistRepository _repository;

  @override
  Future<Either<Failure, List<Watchlist>>> call(DeleteWatchlistParams params) async {
    final current = await _repository.getWatchlists();
    final readFailure = current.leftOrNull;
    if (readFailure != null) return Left(readFailure);

    final watchlists = current.rightOrNull ?? const <Watchlist>[];
    final updated = watchlists.where((Watchlist item) => item.id != params.watchlistId).toList();
    if (updated.length == watchlists.length) {
      return Left(WatchlistNotFoundFailure(params.watchlistId));
    }

    final saved = await _repository.saveWatchlists(updated);
    final saveFailure = saved.leftOrNull;
    if (saveFailure != null) return Left(saveFailure);

    return Right(List<Watchlist>.unmodifiable(updated));
  }
}
