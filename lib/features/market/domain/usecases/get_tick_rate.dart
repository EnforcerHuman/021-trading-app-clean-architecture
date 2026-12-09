import 'package:dartz/dartz.dart' show Either;
import 'package:injectable/injectable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/market_repository.dart';

/// Reads the rate the mock feed is currently emitting at.
@injectable
class GetTickRate implements UseCase<int, NoParams> {
  /// Creates the use case.
  const GetTickRate(this._repository);

  final MarketRepository _repository;

  @override
  Future<Either<Failure, int>> call(NoParams params) => _repository.getTickRate();
}
