import 'package:equatable/equatable.dart';

/// The value carried by `Either<Failure, Unit>` when an operation succeeds but
/// has nothing to return.
class Unit extends Equatable {
  /// Creates the single unit value.
  const Unit();

  @override
  List<Object?> get props => const <Object?>[];
}
