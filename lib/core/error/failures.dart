import 'package:equatable/equatable.dart';

import '../entities/money.dart';

/// Base type for every error the domain layer can return to the presentation
/// layer. Failures are values: they are returned inside `Either`, never thrown
/// across a layer boundary.
sealed class Failure extends Equatable {
  const Failure();

  @override
  List<Object?> get props => const <Object?>[];
}

/// Reason an input was rejected by the domain.
enum InvalidInputReason {
  /// A watchlist name was blank.
  emptyName,

  /// A quantity field was blank.
  emptyQuantity,

  /// A quantity field was not a number.
  notANumber,

  /// A quantity field was negative.
  negativeQuantity,

  /// A quantity field had a fractional part.
  fractionalQuantity,

  /// A quantity field was zero.
  zeroQuantity,

  /// A quantity field was above the supported maximum.
  quantityTooLarge,

  /// A requested tick rate was outside the supported range.
  tickRateOutOfRange,
}

/// The user supplied input the domain cannot accept.
final class InvalidInputFailure extends Failure {
  /// Creates the failure for [reason].
  const InvalidInputFailure(this.reason);

  /// What was wrong with the input.
  final InvalidInputReason reason;

  @override
  List<Object?> get props => <Object?>[reason];
}

/// There is no connection, so a remote call cannot be attempted.
final class NetworkFailure extends Failure {
  /// Creates the failure.
  const NetworkFailure();
}

/// Locally stored data exists but could not be decoded.
final class CacheFailure extends Failure {
  /// Creates the failure.
  const CacheFailure();
}

/// Locally stored data could not be written or read.
final class PersistenceFailure extends Failure {
  /// Creates the failure.
  const PersistenceFailure();
}

/// A price or stock was requested for a symbol the feed does not carry.
final class UnknownSymbolFailure extends Failure {
  /// Creates the failure for [symbol].
  const UnknownSymbolFailure(this.symbol);

  /// The symbol that could not be found.
  final String symbol;

  @override
  List<Object?> get props => <Object?>[symbol];
}

/// A watchlist was requested or modified but no longer exists.
final class WatchlistNotFoundFailure extends Failure {
  /// Creates the failure for [watchlistId].
  const WatchlistNotFoundFailure(this.watchlistId);

  /// Id of the watchlist that could not be found.
  final String watchlistId;

  @override
  List<Object?> get props => <Object?>[watchlistId];
}

/// An order was requested by id but does not exist.
final class OrderNotFoundFailure extends Failure {
  /// Creates the failure for [orderId].
  const OrderNotFoundFailure(this.orderId);

  /// Id of the order that could not be found.
  final String orderId;

  @override
  List<Object?> get props => <Object?>[orderId];
}

/// A buy order costs more than the wallet holds.
final class InsufficientBalanceFailure extends Failure {
  /// Creates the failure with the amounts that were compared.
  const InsufficientBalanceFailure({
    required this.requiredAmount,
    required this.availableBalance,
  });

  /// Value of the order that was attempted.
  final Money requiredAmount;

  /// Balance available at the time of the attempt.
  final Money availableBalance;

  @override
  List<Object?> get props => <Object?>[requiredAmount, availableBalance];
}

/// A sell order asks for more shares than the portfolio holds.
final class InsufficientHoldingsFailure extends Failure {
  /// Creates the failure with the quantities that were compared.
  const InsufficientHoldingsFailure({
    required this.symbol,
    required this.requestedQuantity,
    required this.heldQuantity,
  });

  /// Symbol the order was placed for.
  final String symbol;

  /// Quantity the order asked for.
  final int requestedQuantity;

  /// Quantity actually held.
  final int heldQuantity;

  @override
  List<Object?> get props => <Object?>[symbol, requestedQuantity, heldQuantity];
}

/// A remote call failed for a reason other than connectivity.
final class ServerFailure extends Failure {
  /// Creates the failure with a description of the problem.
  const ServerFailure(this.message);

  /// Description of the failure.
  final String message;

  @override
  List<Object?> get props => <Object?>[message];
}
