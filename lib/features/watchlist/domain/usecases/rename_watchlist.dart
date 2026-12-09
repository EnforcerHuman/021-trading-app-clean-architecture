import 'package:dartz/dartz.dart' show Either, Left, Right;
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../../core/utils/either_extensions.dart';
import '../entities/watchlist.dart';
import '../repositories/watchlist_repository.dart';

/// Parameters for [RenameWatchlist].
class RenameWatchlistParams extends Equatable {
  /// Creates the parameters.
  const RenameWatchlistParams({required this.watchlistId, required this.name});

  /// Watchlist to rename.
  final String watchlistId;

  /// New name typed by the person.
  final String name;

  @override
  List<Object?> get props => <Object?>[watchlistId, name];
}

/// Changes the name of one watchlist.
@injectable
class RenameWatchlist implements UseCase<List<Watchlist>, RenameWatchlistParams> {
  /// Creates the use case.
  const RenameWatchlist(this._repository);

  final WatchlistRepository _repository;

  @override
  Future<Either<Failure, List<Watchlist>>> call(RenameWatchlistParams params) async {
    final name = params.name.trim();
    if (name.isEmpty) return const Left(InvalidInputFailure(InvalidInputReason.emptyName));

    final current = await _repository.getWatchlists();
    final readFailure = current.leftOrNull;
    if (readFailure != null) return Left(readFailure);

    final watchlists = current.rightOrNull ?? const <Watchlist>[];
    if (!watchlists.any((Watchlist item) => item.id == params.watchlistId)) {
      return Left(WatchlistNotFoundFailure(params.watchlistId));
    }

    final updated = <Watchlist>[
      for (final watchlist in watchlists)
        if (watchlist.id == params.watchlistId) watchlist.copyWith(name: name) else watchlist,
    ];

    final saved = await _repository.saveWatchlists(updated);
    final saveFailure = saved.leftOrNull;
    if (saveFailure != null) return Left(saveFailure);

    return Right(List<Watchlist>.unmodifiable(updated));
  }
}
