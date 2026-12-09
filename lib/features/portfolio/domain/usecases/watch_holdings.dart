import 'package:injectable/injectable.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/holding.dart';
import '../repositories/portfolio_repository.dart';

/// Follows holdings changes.
@injectable
class WatchHoldings implements StreamUseCase<List<Holding>, NoParams> {
  /// Creates the use case.
  const WatchHoldings(this._repository);

  final PortfolioRepository _repository;

  @override
  Stream<List<Holding>> call(NoParams params) => _repository.watchHoldings();
}
