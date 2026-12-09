import 'package:equatable/equatable.dart';

import '../../domain/entities/trade_order.dart';

/// Everything the confirmation screen can show.
sealed class ConfirmationState extends Equatable {
  const ConfirmationState();

  @override
  List<Object?> get props => const <Object?>[];
}

/// The order is being loaded.
final class ConfirmationLoading extends ConfirmationState {
  /// Creates the state.
  const ConfirmationLoading();
}

/// The order is known.
final class ConfirmationLoaded extends ConfirmationState {
  /// Creates the state.
  const ConfirmationLoaded(this.order);

  /// The filled order.
  final TradeOrder order;

  @override
  List<Object?> get props => <Object?>[order];
}

/// The order could not be loaded.
final class ConfirmationFailure extends ConfirmationState {
  /// Creates the state with a message ready to show.
  const ConfirmationFailure(this.message);

  /// What to tell the person.
  final String message;

  @override
  List<Object?> get props => <Object?>[message];
}
