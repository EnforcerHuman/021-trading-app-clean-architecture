import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/usecases/usecase.dart';
import '../../../../core/utils/either_extensions.dart';
import '../../../../core/utils/failure_messages.dart';
import '../../domain/entities/quote.dart';
import '../../domain/entities/stock.dart';
import '../../domain/market_limits.dart';
import '../../domain/usecases/get_stocks.dart';
import '../../domain/usecases/get_tick_rate.dart';
import '../../domain/usecases/set_tick_rate.dart';
import '../../domain/usecases/watch_quote.dart';
import '../../domain/usecases/watch_tick_rate.dart';
import 'market_event.dart';
import 'market_state.dart';

/// Owns the market screen's data: the stock list, the tick rate control and the
/// per-symbol quote streams every other screen binds to.
///
/// The bloc lives above the router because the feed and its tick rate are app
/// wide: a watchlist row, a holding and an open ticket for the same symbol must
/// show the same price.
@injectable
class MarketBloc extends Bloc<MarketEvent, MarketState> {
  /// Creates the bloc.
  MarketBloc(
    this._getStocks,
    this._getTickRate,
    this._watchTickRate,
    this._setTickRate,
    this._watchQuote,
  ) : super(const MarketInitial()) {
    on<MarketStarted>(_onStarted);
    on<MarketRetryRequested>(_onRetryRequested);
    on<MarketTickRateChanged>(_onTickRateChanged);
    on<MarketStressToggled>(_onStressToggled);
    on<MarketTickRateUpdated>(_onTickRateUpdated);
  }

  final GetStocks _getStocks;
  final GetTickRate _getTickRate;
  final WatchTickRate _watchTickRate;
  final SetTickRate _setTickRate;
  final WatchQuote _watchQuote;

  final Map<String, Stream<Quote>> _quoteStreams = <String, Stream<Quote>>{};
  StreamSubscription<int>? _tickRateSubscription;

  /// Live quotes for [symbol].
  ///
  /// The stream is cached so rebuilding a row does not resubscribe, and it is
  /// multi-subscription so a symbol shown twice (two watchlists, a holding and
  /// a ticket) feeds every listener from the same ticks.
  Stream<Quote> quoteStream(String symbol) =>
      _quoteStreams.putIfAbsent(symbol, () => _watchQuote(WatchQuoteParams(symbol: symbol)));

  @override
  Future<void> close() async {
    await _tickRateSubscription?.cancel();
    _quoteStreams.clear();
    return super.close();
  }

  Future<void> _onStarted(MarketStarted event, Emitter<MarketState> emit) => _load(emit);

  Future<void> _onRetryRequested(MarketRetryRequested event, Emitter<MarketState> emit) =>
      _load(emit);

  Future<void> _onTickRateUpdated(MarketTickRateUpdated event, Emitter<MarketState> emit) async {
    final current = state;
    if (current is! MarketLoaded || current.tickRate == event.ticksPerSecond) return;
    emit(current.copyWith(tickRate: event.ticksPerSecond));
  }

  Future<void> _onTickRateChanged(MarketTickRateChanged event, Emitter<MarketState> emit) async {
    final current = state;
    if (current is! MarketLoaded) return;

    final result = await _setTickRate(SetTickRateParams(ticksPerSecond: event.ticksPerSecond));
    if (isClosed) return;

    final failure = result.leftOrNull;
    if (failure != null) {
      emit(current.copyWith(actionError: FailureMessages.of(failure)));
      return;
    }
    emit(current.copyWith(tickRate: event.ticksPerSecond, clearActionError: true));
  }

  Future<void> _onStressToggled(MarketStressToggled event, Emitter<MarketState> emit) async {
    final current = state;
    if (current is! MarketLoaded) return;
    final nextRate = current.tickRate >= MarketLimits.stressTickRate
        ? MarketLimits.defaultTickRate
        : MarketLimits.stressTickRate;
    add(MarketTickRateChanged(nextRate));
  }

  Future<void> _load(Emitter<MarketState> emit) async {
    emit(const MarketLoading());

    final stocksResult = await _getStocks(const NoParams());
    if (isClosed) return;
    final stocksFailure = stocksResult.leftOrNull;
    if (stocksFailure != null) {
      emit(MarketFailure(FailureMessages.of(stocksFailure)));
      return;
    }

    final tickRateResult = await _getTickRate(const NoParams());
    if (isClosed) return;
    final tickRateFailure = tickRateResult.leftOrNull;
    if (tickRateFailure != null) {
      emit(MarketFailure(FailureMessages.of(tickRateFailure)));
      return;
    }

    final List<Stock> stocks = stocksResult.rightOrNull ?? const <Stock>[];
    emit(MarketLoaded(
      stocks: stocks,
      tickRate: tickRateResult.rightOrNull ?? MarketLimits.defaultTickRate,
    ));
    _listenToTickRate();
  }

  void _listenToTickRate() {
    _tickRateSubscription ??= _watchTickRate(const NoParams())
        .listen((int ticksPerSecond) => add(MarketTickRateUpdated(ticksPerSecond)));
  }
}
