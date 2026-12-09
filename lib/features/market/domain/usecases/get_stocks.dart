import 'package:dartz/dartz.dart' show Either;
import 'package:injectable/injectable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/stock.dart';
import '../repositories/market_repository.dart';

/// Loads the stocks the feed carries.
@injectable
class GetStocks implements UseCase<List<Stock>, NoParams> {
  /// Creates the use case.
  const GetStocks(this._repository);

  final MarketRepository _repository;

  @override
  Future<Either<Failure, List<Stock>>> call(NoParams params) => _repository.getStocks();
}
