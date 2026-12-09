import 'package:bloc/bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/utils/either_extensions.dart';
import '../../../../core/utils/failure_messages.dart';
import '../../domain/usecases/get_order_by_id.dart';
import 'confirmation_state.dart';

/// Loads the order shown on the confirmation screen.
///
/// A cubit is enough here: the screen has one job, load one order by id, and no
/// events beyond that.
@injectable
class ConfirmationCubit extends Cubit<ConfirmationState> {
  /// Creates the cubit.
  ConfirmationCubit(this._getOrderById) : super(const ConfirmationLoading());

  final GetOrderById _getOrderById;

  /// Loads the order with [orderId].
  Future<void> load(String orderId) async {
    emit(const ConfirmationLoading());
    final result = await _getOrderById(GetOrderByIdParams(orderId: orderId));
    if (isClosed) return;

    final failure = result.leftOrNull;
    if (failure != null) {
      emit(ConfirmationFailure(FailureMessages.of(failure)));
      return;
    }
    emit(ConfirmationLoaded(result.rightOrNull!));
  }
}
