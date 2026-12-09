import 'package:dartz/dartz.dart' show Either;
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../../core/utils/unit.dart';
import '../repositories/market_repository.dart';

/// Parameters for [SetTickRate].
class SetTickRateParams extends Equatable {
  /// Creates the parameters.
  const SetTickRateParams({required this.ticksPerSecond});

  /// Requested ticks per second across all symbols.
  final int ticksPerSecond;

  @override
  List<Object?> get props => <Object?>[ticksPerSecond];
}

/// Changes how fast the mock feed emits ticks.
@injectable
class SetTickRate implements UseCase<Unit, SetTickRateParams> {
  /// Creates the use case.
  const SetTickRate(this._repository);

  final MarketRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(SetTickRateParams params) =>
      _repository.setTickRate(params.ticksPerSecond);
}
