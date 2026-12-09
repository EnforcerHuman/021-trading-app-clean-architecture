import 'package:dartz/dartz.dart' show Either, Left, Right;
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../../core/utils/either_extensions.dart';
import '../../../../core/utils/id_generator.dart';
import '../entities/watchlist.dart';
import '../repositories/watchlist_repository.dart';

/// Parameters for [CreateWatchlist].
class CreateWatchlistParams extends Equatable {
  /// Creates the parameters.
  const CreateWatchlistParams({required this.name});

  /// Name typed by the person.
  final String name;

  @override
  List<Object?> get props => <Object?>[name];
}

/// Adds an empty watchlist with the given name.
@injectable
class CreateWatchlist implements UseCase<List<Watchlist>, CreateWatchlistParams> {
  /// Creates the use case.
  const CreateWatchlist(this._repository, this._idGenerator);

  final WatchlistRepository _repository;
  final IdGenerator _idGenerator;

  @override
  Future<Either<Failure, List<Watchlist>>> call(CreateWatchlistParams params) async {
    final name = params.name.trim();
    if (name.isEmpty) return const Left(InvalidInputFailure(InvalidInputReason.emptyName));

    final current = await _repository.getWatchlists();
    final readFailure = current.leftOrNull;
    if (readFailure != null) return Left(readFailure);

    final watchlists = <Watchlist>[
      ...current.rightOrNull ?? const <Watchlist>[],
      Watchlist(id: _idGenerator.next(), name: name, symbols: const <String>[]),
    ];

    final saved = await _repository.saveWatchlists(watchlists);
    final saveFailure = saved.leftOrNull;
    if (saveFailure != null) return Left(saveFailure);

    return Right(List<Watchlist>.unmodifiable(watchlists));
  }
}
