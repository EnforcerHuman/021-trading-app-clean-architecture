import 'package:injectable/injectable.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/market_repository.dart';

/// Follows tick rate changes so the debug control stays in sync with the feed.
@injectable
class WatchTickRate implements StreamUseCase<int, NoParams> {
  /// Creates the use case.
  const WatchTickRate(this._repository);

  final MarketRepository _repository;

  @override
  Stream<int> call(NoParams params) => _repository.watchTickRate();
}
