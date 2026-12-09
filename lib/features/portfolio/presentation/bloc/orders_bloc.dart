import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../../core/utils/either_extensions.dart';
import '../../../../core/utils/failure_messages.dart';
import '../../domain/entities/trade_order.dart';
import '../../domain/usecases/get_orders.dart';
import '../../domain/usecases/watch_orders.dart';
import 'orders_event.dart';
import 'orders_state.dart';

/// Keeps the order history current, including orders placed from the ticket.
@injectable
class OrdersBloc extends Bloc<OrdersEvent, OrdersState> {
  /// Creates the bloc.
  OrdersBloc(this._getOrders, this._watchOrders) : super(const OrdersInitial()) {
    on<OrdersStarted>(_onStarted);
    on<OrdersRetryRequested>(_onRetryRequested);
    on<OrdersUpdated>(_onUpdated);
    on<OrdersStreamFailed>(_onStreamFailed);
  }

  final GetOrders _getOrders;
  final WatchOrders _watchOrders;

  StreamSubscription<List<TradeOrder>>? _subscription;

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }

  Future<void> _onStarted(OrdersStarted event, Emitter<OrdersState> emit) async {
    emit(const OrdersLoading());
    final result = await _getOrders(const NoParams());
    if (isClosed) return;

    final failure = result.leftOrNull;
    if (failure != null) {
      emit(OrdersFailure(FailureMessages.of(failure)));
      return;
    }
    emit(OrdersLoaded(result.rightOrNull!));
    _subscription ??= _watchOrders(const NoParams()).listen(
      (List<TradeOrder> orders) => add(OrdersUpdated(orders)),
      onError: (Object error, StackTrace stackTrace) => add(const OrdersStreamFailed()),
    );
  }

  Future<void> _onRetryRequested(OrdersRetryRequested event, Emitter<OrdersState> emit) async {
    await _subscription?.cancel();
    _subscription = null;
    await _onStarted(const OrdersStarted(), emit);
  }

  Future<void> _onUpdated(OrdersUpdated event, Emitter<OrdersState> emit) async {
    emit(OrdersLoaded(event.orders));
  }

  Future<void> _onStreamFailed(OrdersStreamFailed event, Emitter<OrdersState> emit) async {
    emit(const OrdersFailure(AppStrings.errorStorage));
  }
}
