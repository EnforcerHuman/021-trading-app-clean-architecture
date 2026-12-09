import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/entities/money.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../../core/utils/either_extensions.dart';
import '../../../../core/utils/failure_messages.dart';
import '../../../market/domain/entities/quote.dart';
import '../../../market/domain/usecases/watch_quote.dart';
import '../../domain/entities/trade_order.dart';
import '../../domain/entities/wallet.dart';
import '../../domain/usecases/get_wallet.dart';
import '../../domain/usecases/place_order.dart';
import '../../domain/usecases/validate_order_quantity.dart';
import '../../domain/usecases/watch_wallet.dart';
import 'ticket_event.dart';
import 'ticket_state.dart';

/// Drives the trade ticket.
///
/// The ticket follows the symbol's live price and the wallet while it is open,
/// so the price and the projected order value move with the market, and it
/// validates the quantity with the same use case the order itself uses.
@injectable
class TicketBloc extends Bloc<TicketEvent, TicketState> {
  /// Creates the bloc.
  TicketBloc(
    this._watchQuote,
    this._getWallet,
    this._watchWallet,
    this._validateQuantity,
    this._placeOrder,
  ) : super(const TicketLoading()) {
    on<TicketStarted>(_onStarted);
    on<TicketSideChanged>(_onSideChanged);
    on<TicketQuantityChanged>(_onQuantityChanged);
    on<TicketSubmitted>(_onSubmitted);
    on<TicketQuoteUpdated>(_onQuoteUpdated);
    on<TicketWalletUpdated>(_onWalletUpdated);
  }

  final WatchQuote _watchQuote;
  final GetWallet _getWallet;
  final WatchWallet _watchWallet;
  final ValidateOrderQuantity _validateQuantity;
  final PlaceOrder _placeOrder;

  StreamSubscription<Quote>? _quoteSubscription;
  StreamSubscription<Wallet>? _walletSubscription;

  @override
  Future<void> close() async {
    await _quoteSubscription?.cancel();
    await _walletSubscription?.cancel();
    return super.close();
  }

  Future<void> _onStarted(TicketStarted event, Emitter<TicketState> emit) async {
    emit(const TicketLoading());

    final walletResult = await _getWallet(const NoParams());
    if (isClosed) return;
    final walletFailure = walletResult.leftOrNull;
    if (walletFailure != null) {
      emit(TicketFailure(FailureMessages.of(walletFailure)));
      return;
    }

    emit(TicketReady(
      symbol: event.symbol,
      side: OrderSide.buy,
      quantityText: '',
      orderValue: const Money.zero(),
      walletBalance: walletResult.rightOrNull!.balance,
    ));

    _quoteSubscription = _watchQuote(WatchQuoteParams(symbol: event.symbol))
        .listen((Quote quote) => add(TicketQuoteUpdated(quote)));
    _walletSubscription = _watchWallet(const NoParams())
        .listen((Wallet wallet) => add(TicketWalletUpdated(wallet)));
  }

  Future<void> _onSideChanged(TicketSideChanged event, Emitter<TicketState> emit) async {
    final current = state;
    if (current is! TicketReady) return;
    emit(current.copyWith(side: event.side, clearSubmitError: true));
  }

  Future<void> _onQuantityChanged(
    TicketQuantityChanged event,
    Emitter<TicketState> emit,
  ) async {
    final current = state;
    if (current is! TicketReady) return;

    final validation = await _validateQuantity(
      ValidateOrderQuantityParams(quantityText: event.quantityText),
    );
    if (isClosed) return;

    final failure = validation.leftOrNull;
    emit(current.copyWith(
      quantityText: event.quantityText,
      quantityError: failure == null ? null : FailureMessages.of(failure),
      clearQuantityError: failure == null,
      clearSubmitError: true,
      orderValue: _valueOf(current.lastTradedPrice, validation.rightOrNull ?? 0),
    ));
  }

  Future<void> _onSubmitted(TicketSubmitted event, Emitter<TicketState> emit) async {
    final current = state;
    if (current is! TicketReady || current.isSubmitting) return;

    emit(current.copyWith(isSubmitting: true, clearSubmitError: true));
    final result = await _placeOrder(PlaceOrderParams(
      symbol: current.symbol,
      side: current.side,
      quantityText: current.quantityText,
    ));
    if (isClosed) return;

    final failure = result.leftOrNull;
    if (failure != null) {
      emit(current.copyWith(isSubmitting: false, submitError: FailureMessages.of(failure)));
      return;
    }
    emit(TicketPlaced(result.rightOrNull!));
  }

  Future<void> _onQuoteUpdated(TicketQuoteUpdated event, Emitter<TicketState> emit) async {
    final current = state;
    if (current is! TicketReady) return;
    final quantity = int.tryParse(current.quantityText.trim()) ?? 0;
    emit(current.copyWith(
      lastTradedPrice: event.quote.lastTradedPrice,
      lastDirection: event.quote.direction,
      orderValue: event.quote.lastTradedPrice.times(quantity),
    ));
  }

  Future<void> _onWalletUpdated(TicketWalletUpdated event, Emitter<TicketState> emit) async {
    final current = state;
    if (current is! TicketReady) return;
    emit(current.copyWith(walletBalance: event.wallet.balance));
  }

  Money _valueOf(Money? price, int quantity) =>
      price == null ? const Money.zero() : price.times(quantity);
}
