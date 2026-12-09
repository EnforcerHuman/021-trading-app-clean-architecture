import 'package:dartz/dartz.dart' show Either;
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/trade_order.dart';
import '../repositories/portfolio_repository.dart';

/// Parameters for [GetOrderById].
class GetOrderByIdParams extends Equatable {
  /// Creates the parameters.
  const GetOrderByIdParams({required this.orderId});

  /// Order to load.
  final String orderId;

  @override
  List<Object?> get props => <Object?>[orderId];
}

/// Loads a single order, used by the confirmation screen.
@injectable
class GetOrderById implements UseCase<TradeOrder, GetOrderByIdParams> {
  /// Creates the use case.
  const GetOrderById(this._repository);

  final PortfolioRepository _repository;

  @override
  Future<Either<Failure, TradeOrder>> call(GetOrderByIdParams params) =>
      _repository.getOrderById(params.orderId);
}
