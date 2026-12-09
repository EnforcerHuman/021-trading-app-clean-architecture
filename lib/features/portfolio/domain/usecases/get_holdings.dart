import 'package:dartz/dartz.dart' show Either;
import 'package:injectable/injectable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/holding.dart';
import '../repositories/portfolio_repository.dart';

/// Loads the shares currently held.
@injectable
class GetHoldings implements UseCase<List<Holding>, NoParams> {
  /// Creates the use case.
  const GetHoldings(this._repository);

  final PortfolioRepository _repository;

  @override
  Future<Either<Failure, List<Holding>>> call(NoParams params) => _repository.getHoldings();
}
