import 'package:injectable/injectable.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/trade_order.dart';
import '../repositories/portfolio_repository.dart';

/// Follows order history changes.
@injectable
class WatchOrders implements StreamUseCase<List<TradeOrder>, NoParams> {
  /// Creates the use case.
  const WatchOrders(this._repository);

  final PortfolioRepository _repository;

  @override
  Stream<List<TradeOrder>> call(NoParams params) => _repository.watchOrders();
}
