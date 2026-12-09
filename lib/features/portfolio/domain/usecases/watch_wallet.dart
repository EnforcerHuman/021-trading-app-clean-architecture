import 'package:injectable/injectable.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/wallet.dart';
import '../repositories/portfolio_repository.dart';

/// Follows cash balance changes.
@injectable
class WatchWallet implements StreamUseCase<Wallet, NoParams> {
  /// Creates the use case.
  const WatchWallet(this._repository);

  final PortfolioRepository _repository;

  @override
  Stream<Wallet> call(NoParams params) => _repository.watchWallet();
}
