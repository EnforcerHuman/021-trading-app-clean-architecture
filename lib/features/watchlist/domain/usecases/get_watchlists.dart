import 'package:dartz/dartz.dart' show Either;
import 'package:injectable/injectable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/watchlist.dart';
import '../repositories/watchlist_repository.dart';

/// Loads every saved watchlist.
@injectable
class GetWatchlists implements UseCase<List<Watchlist>, NoParams> {
  /// Creates the use case.
  const GetWatchlists(this._repository);

  final WatchlistRepository _repository;

  @override
  Future<Either<Failure, List<Watchlist>>> call(NoParams params) => _repository.getWatchlists();
}
