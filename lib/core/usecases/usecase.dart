import 'package:dartz/dartz.dart' show Either;
import 'package:equatable/equatable.dart';

import '../error/failures.dart';

/// A single business action that returns one value.
///
/// Use cases are the only way the presentation layer reaches domain logic;
/// BLoCs depend on them and never on repositories directly.
abstract class UseCase<Result, Params> {
  /// Runs the action with [params].
  Future<Either<Failure, Result>> call(Params params);
}

/// A business action that keeps producing values over time, such as live
/// prices. Failures arrive as a single error event on the stream.
abstract class StreamUseCase<Result, Params> {
  /// Starts the action with [params].
  Stream<Result> call(Params params);
}

/// Parameters for a use case that needs no input.
class NoParams extends Equatable {
  /// Creates the parameter object.
  const NoParams();

  @override
  List<Object?> get props => const <Object?>[];
}
