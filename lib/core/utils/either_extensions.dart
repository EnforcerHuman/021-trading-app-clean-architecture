import 'package:dartz/dartz.dart' show Either;

/// Reads one side of an [Either] without switching on it, which keeps BLoC
/// handlers short.
extension EitherExtensions<L, R> on Either<L, R> {
  /// The right value, or null when this result is a failure.
  R? get rightOrNull => fold<R?>((_) => null, (right) => right);

  /// The failure, or null when this result succeeded.
  L? get leftOrNull => fold<L?>((left) => left, (_) => null);
}
