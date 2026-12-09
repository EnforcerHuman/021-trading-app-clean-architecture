import 'package:dartz/dartz.dart' show Either;
import 'package:injectable/injectable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/wallet.dart';
import '../repositories/portfolio_repository.dart';

/// Loads the cash balance.
@injectable
class GetWallet implements UseCase<Wallet, NoParams> {
  /// Creates the use case.
  const GetWallet(this._repository);

  final PortfolioRepository _repository;

  @override
  Future<Either<Failure, Wallet>> call(NoParams params) => _repository.getWallet();
}
