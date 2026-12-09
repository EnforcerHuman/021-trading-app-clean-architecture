import 'package:bloc/bloc.dart';
import 'package:dartz/dartz.dart' show Either;
import 'package:injectable/injectable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../../core/utils/either_extensions.dart';
import '../../../../core/utils/failure_messages.dart';
import '../../../market/domain/entities/stock.dart';
import '../../../market/domain/usecases/get_stocks.dart';
import '../../domain/entities/watchlist.dart';
import '../../domain/usecases/add_stock_to_watchlist.dart';
import '../../domain/usecases/create_watchlist.dart';
import '../../domain/usecases/delete_watchlist.dart';
import '../../domain/usecases/get_watchlists.dart';
import '../../domain/usecases/remove_stock_from_watchlist.dart';
import '../../domain/usecases/rename_watchlist.dart';
import '../../domain/usecases/reorder_watchlist_stocks.dart';
import 'watchlist_event.dart';
import 'watchlist_state.dart';

/// Drives the watchlists screen.
///
/// Every change goes through a use case, which validates it and persists the
/// new list; the bloc only holds the result and turns failures into messages.
@injectable
class WatchlistBloc extends Bloc<WatchlistEvent, WatchlistState> {
  /// Creates the bloc.
  WatchlistBloc(
    this._getWatchlists,
    this._getStocks,
    this._createWatchlist,
    this._renameWatchlist,
    this._deleteWatchlist,
    this._addStock,
    this._removeStock,
    this._reorderStocks,
  ) : super(const WatchlistInitial()) {
    on<WatchlistStarted>(_onStarted);
    on<WatchlistRetryRequested>(_onRetryRequested);
    on<WatchlistCreated>(_onCreated);
    on<WatchlistRenamed>(_onRenamed);
    on<WatchlistDeleted>(_onDeleted);
    on<WatchlistStockAdded>(_onStockAdded);
    on<WatchlistStockRemoved>(_onStockRemoved);
    on<WatchlistStockReordered>(_onStockReordered);
  }

  final GetWatchlists _getWatchlists;
  final GetStocks _getStocks;
  final CreateWatchlist _createWatchlist;
  final RenameWatchlist _renameWatchlist;
  final DeleteWatchlist _deleteWatchlist;
  final AddStockToWatchlist _addStock;
  final RemoveStockFromWatchlist _removeStock;
  final ReorderWatchlistStocks _reorderStocks;

  Future<void> _onStarted(WatchlistStarted event, Emitter<WatchlistState> emit) => _load(emit);

  Future<void> _onRetryRequested(WatchlistRetryRequested event, Emitter<WatchlistState> emit) =>
      _load(emit);

  Future<void> _onCreated(WatchlistCreated event, Emitter<WatchlistState> emit) =>
      _apply(emit, () => _createWatchlist(CreateWatchlistParams(name: event.name)));

  Future<void> _onRenamed(WatchlistRenamed event, Emitter<WatchlistState> emit) => _apply(
        emit,
        () => _renameWatchlist(
          RenameWatchlistParams(watchlistId: event.watchlistId, name: event.name),
        ),
      );

  Future<void> _onDeleted(WatchlistDeleted event, Emitter<WatchlistState> emit) => _apply(
        emit,
        () => _deleteWatchlist(DeleteWatchlistParams(watchlistId: event.watchlistId)),
      );

  Future<void> _onStockAdded(WatchlistStockAdded event, Emitter<WatchlistState> emit) => _apply(
        emit,
        () => _addStock(
          AddStockToWatchlistParams(watchlistId: event.watchlistId, symbol: event.symbol),
        ),
      );

  Future<void> _onStockRemoved(WatchlistStockRemoved event, Emitter<WatchlistState> emit) =>
      _apply(
        emit,
        () => _removeStock(
          RemoveStockFromWatchlistParams(watchlistId: event.watchlistId, symbol: event.symbol),
        ),
      );

  Future<void> _onStockReordered(WatchlistStockReordered event, Emitter<WatchlistState> emit) =>
      _apply(
        emit,
        () => _reorderStocks(
          ReorderWatchlistStocksParams(
            watchlistId: event.watchlistId,
            oldIndex: event.oldIndex,
            newIndex: event.newIndex,
          ),
        ),
      );

  Future<void> _load(Emitter<WatchlistState> emit) async {
    emit(const WatchlistLoading());

    final watchlistsResult = await _getWatchlists(const NoParams());
    if (isClosed) return;
    final watchlistsFailure = watchlistsResult.leftOrNull;
    if (watchlistsFailure != null) {
      emit(WatchlistFailure(FailureMessages.of(watchlistsFailure)));
      return;
    }

    final stocksResult = await _getStocks(const NoParams());
    if (isClosed) return;
    final stocksFailure = stocksResult.leftOrNull;
    if (stocksFailure != null) {
      emit(WatchlistFailure(FailureMessages.of(stocksFailure)));
      return;
    }

    emit(WatchlistLoaded(
      watchlists: watchlistsResult.rightOrNull ?? const <Watchlist>[],
      stocks: stocksResult.rightOrNull ?? const <Stock>[],
    ));
  }

  /// Runs a change use case and folds its result into the loaded state.
  Future<void> _apply(
    Emitter<WatchlistState> emit,
    Future<Either<Failure, List<Watchlist>>> Function() action,
  ) async {
    final current = state;
    if (current is! WatchlistLoaded) return;

    final result = await action();
    if (isClosed) return;

    final failure = result.leftOrNull;
    if (failure != null) {
      emit(current.copyWith(actionError: FailureMessages.of(failure)));
      return;
    }
    emit(current.copyWith(
      watchlists: result.rightOrNull ?? current.watchlists,
      clearActionError: true,
    ));
  }
}
