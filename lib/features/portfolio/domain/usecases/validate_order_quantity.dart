import 'package:dartz/dartz.dart' show Either, Left, Right;
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';

/// Parameters for [ValidateOrderQuantity].
class ValidateOrderQuantityParams extends Equatable {
  /// Creates the parameters.
  const ValidateOrderQuantityParams({required this.quantityText});

  /// Raw text typed into the quantity field.
  final String quantityText;

  @override
  List<Object?> get props => <Object?>[quantityText];
}

/// Turns the quantity field into a whole number of shares, or explains why it
/// cannot be used.
///
/// Kept as its own use case so the ticket can show an error while the person
/// types, using exactly the rule the order itself is checked against.
@injectable
class ValidateOrderQuantity implements UseCase<int, ValidateOrderQuantityParams> {
  /// Creates the use case.
  const ValidateOrderQuantity();

  /// Largest quantity an order may ask for.
  static const int maxQuantity = 1000000;

  @override
  Future<Either<Failure, int>> call(ValidateOrderQuantityParams params) async {
    final text = params.quantityText.trim();
    if (text.isEmpty) {
      return const Left<Failure, int>(InvalidInputFailure(InvalidInputReason.emptyQuantity));
    }
    if (text.startsWith('-')) {
      return const Left<Failure, int>(InvalidInputFailure(InvalidInputReason.negativeQuantity));
    }
    if (text.contains('.')) {
      return const Left<Failure, int>(InvalidInputFailure(InvalidInputReason.fractionalQuantity));
    }
    final quantity = int.tryParse(text);
    if (quantity == null) {
      return const Left<Failure, int>(InvalidInputFailure(InvalidInputReason.notANumber));
    }
    if (quantity == 0) {
      return const Left<Failure, int>(InvalidInputFailure(InvalidInputReason.zeroQuantity));
    }
    if (quantity > maxQuantity) {
      return const Left<Failure, int>(InvalidInputFailure(InvalidInputReason.quantityTooLarge));
    }
    return Right<Failure, int>(quantity);
  }
}
