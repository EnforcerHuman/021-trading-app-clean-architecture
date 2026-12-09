import '../constants/app_strings.dart';
import '../error/failures.dart';

/// Turns a domain [Failure] into a sentence a person can act on.
///
/// The mapping sits on the presentation side of `core`, so no layer below the
/// UI has to know about copy and every screen uses the same wording for the
/// same problem.
abstract final class FailureMessages {
  /// The message for [failure].
  static String of(Failure failure) => switch (failure) {
        InvalidInputFailure(:final reason) => _invalidInput(reason),
        NetworkFailure() => AppStrings.errorNetwork,
        CacheFailure() || PersistenceFailure() => AppStrings.errorStorage,
        UnknownSymbolFailure() => AppStrings.errorUnknownSymbol,
        WatchlistNotFoundFailure() => AppStrings.errorWatchlistMissing,
        OrderNotFoundFailure() => AppStrings.errorOrderMissing,
        InsufficientBalanceFailure(:final requiredAmount, :final availableBalance) =>
          AppStrings.insufficientBalance(requiredAmount.format(), availableBalance.format()),
        InsufficientHoldingsFailure(:final symbol, :final heldQuantity) =>
          AppStrings.insufficientHoldings(symbol, heldQuantity),
        ServerFailure(:final message) => message,
      };

  static String _invalidInput(InvalidInputReason reason) => switch (reason) {
        InvalidInputReason.emptyName => AppStrings.errorEmptyWatchlistName,
        InvalidInputReason.emptyQuantity => AppStrings.errorEmptyQuantity,
        InvalidInputReason.notANumber => AppStrings.errorQuantityNotANumber,
        InvalidInputReason.negativeQuantity => AppStrings.errorQuantityNegative,
        InvalidInputReason.fractionalQuantity => AppStrings.errorQuantityFractional,
        InvalidInputReason.zeroQuantity => AppStrings.errorQuantityZero,
        InvalidInputReason.quantityTooLarge => AppStrings.errorQuantityTooLarge,
        InvalidInputReason.tickRateOutOfRange => AppStrings.errorTickRateRange,
      };
}
