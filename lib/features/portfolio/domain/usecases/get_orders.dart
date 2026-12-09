import 'package:dartz/dartz.dart' show Either;
import 'package:injectable/injectable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/trade_order.dart';
import '../repositories/portfolio_repository.dart';

/// Loads the order history.
@injectable
class GetOrders implements UseCase<List<TradeOrder>, NoParams> {
  /// Creates the use case.
  const GetOrders(this._repository);

  final PortfolioRepository _repository;

  @override
  Future<Either<Failure, List<TradeOrder>>> call(NoParams params) => _repository.getOrders();
}
