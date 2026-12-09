import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/holdings_summary.dart';
import '../../domain/entities/position.dart';
import '../../domain/usecases/watch_positions.dart';
import 'holdings_event.dart';
import 'holdings_state.dart';

/// Keeps the holdings list valued at live prices and in the chosen order.
///
/// The sorting happens here rather than in the widget, so a row that crosses
/// from loss to gain moves while the person watches and the widget tree only
/// ever draws a list it was handed.
@injectable
class HoldingsBloc extends Bloc<HoldingsEvent, HoldingsState> {
  /// Creates the bloc.
  HoldingsBloc(this._watchPositions) : super(const HoldingsInitial()) {
    on<HoldingsStarted>(_onStarted);
    on<HoldingsRetryRequested>(_onRetryRequested);
    on<HoldingsSortChanged>(_onSortChanged);
    on<HoldingsPositionsUpdated>(_onPositionsUpdated);
    on<HoldingsStreamFailed>(_onStreamFailed);
  }

  final WatchPositions _watchPositions;

  StreamSubscription<List<Position>>? _subscription;
  HoldingSort _sort = HoldingSort.profitLoss;

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }

  Future<void> _onStarted(HoldingsStarted event, Emitter<HoldingsState> emit) async {
    emit(const HoldingsLoading());
    _subscription ??= _watchPositions(const NoParams()).listen(
      (List<Position> positions) => add(HoldingsPositionsUpdated(positions)),
      onError: (Object error, StackTrace stackTrace) => add(const HoldingsStreamFailed()),
    );
  }

  Future<void> _onRetryRequested(
    HoldingsRetryRequested event,
    Emitter<HoldingsState> emit,
  ) async {
    await _subscription?.cancel();
    _subscription = null;
    await _onStarted(const HoldingsStarted(), emit);
  }

  Future<void> _onSortChanged(HoldingsSortChanged event, Emitter<HoldingsState> emit) async {
    _sort = event.sort;
    final current = state;
    if (current is! HoldingsLoaded) return;
    emit(HoldingsLoaded(
      positions: _sorted(current.positions),
      summary: current.summary,
      sort: _sort,
    ));
  }

  Future<void> _onPositionsUpdated(
    HoldingsPositionsUpdated event,
    Emitter<HoldingsState> emit,
  ) async {
    emit(HoldingsLoaded(
      positions: _sorted(event.positions),
      summary: HoldingsSummary.fromPositions(event.positions),
      sort: _sort,
    ));
  }

  Future<void> _onStreamFailed(HoldingsStreamFailed event, Emitter<HoldingsState> emit) async {
    emit(const HoldingsFailure(AppStrings.errorStorage));
  }

  List<Position> _sorted(List<Position> positions) {
    final sorted = <Position>[...positions];
    switch (_sort) {
      case HoldingSort.profitLoss:
        sorted.sort((Position a, Position b) => b.profitLoss.paise.compareTo(a.profitLoss.paise));
      case HoldingSort.symbol:
        sorted.sort((Position a, Position b) => a.symbol.compareTo(b.symbol));
      case HoldingSort.currentValue:
        sorted.sort(
          (Position a, Position b) => b.currentValue.paise.compareTo(a.currentValue.paise),
        );
    }
    return List<Position>.unmodifiable(sorted);
  }
}
