import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart' show left, right;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:trading_app/core/entities/money.dart';
import 'package:trading_app/core/error/failures.dart';
import 'package:trading_app/core/usecases/usecase.dart';
import 'package:trading_app/features/market/domain/entities/stock.dart';
import 'package:trading_app/features/market/domain/usecases/get_stocks.dart';
import 'package:trading_app/features/watchlist/domain/entities/watchlist.dart';
import 'package:trading_app/features/watchlist/domain/usecases/add_stock_to_watchlist.dart';
import 'package:trading_app/features/watchlist/domain/usecases/create_watchlist.dart';
import 'package:trading_app/features/watchlist/domain/usecases/delete_watchlist.dart';
import 'package:trading_app/features/watchlist/domain/usecases/get_watchlists.dart';
import 'package:trading_app/features/watchlist/domain/usecases/remove_stock_from_watchlist.dart';
import 'package:trading_app/features/watchlist/domain/usecases/rename_watchlist.dart';
import 'package:trading_app/features/watchlist/domain/usecases/reorder_watchlist_stocks.dart';
import 'package:trading_app/features/watchlist/presentation/bloc/watchlist_bloc.dart';
import 'package:trading_app/features/watchlist/presentation/bloc/watchlist_event.dart';
import 'package:trading_app/features/watchlist/presentation/bloc/watchlist_state.dart';

class _MockGetWatchlists extends Mock implements GetWatchlists {}

class _MockGetStocks extends Mock implements GetStocks {}

class _MockCreateWatchlist extends Mock implements CreateWatchlist {}

class _MockRenameWatchlist extends Mock implements RenameWatchlist {}

class _MockDeleteWatchlist extends Mock implements DeleteWatchlist {}

class _MockAddStock extends Mock implements AddStockToWatchlist {}

class _MockRemoveStock extends Mock implements RemoveStockFromWatchlist {}

class _MockReorderStocks extends Mock implements ReorderWatchlistStocks {}

void main() {
  late _MockGetWatchlists getWatchlists;
  late _MockGetStocks getStocks;
  late _MockCreateWatchlist createWatchlist;
  late _MockRenameWatchlist renameWatchlist;
  late _MockDeleteWatchlist deleteWatchlist;
  late _MockAddStock addStock;
  late _MockRemoveStock removeStock;
  late _MockReorderStocks reorderStocks;

  final favourites = Watchlist(
    id: 'w1',
    name: 'Favourites',
    symbols: const <String>['RELIANCE', 'TCS'],
  );
  const tcs = Stock(
    symbol: 'TCS',
    name: 'Tata Consultancy Services',
    previousClose: Money.fromPaise(410000),
  );

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const CreateWatchlistParams(name: 'x'));
    registerFallbackValue(const RenameWatchlistParams(watchlistId: 'w1', name: 'x'));
    registerFallbackValue(const DeleteWatchlistParams(watchlistId: 'w1'));
    registerFallbackValue(const AddStockToWatchlistParams(watchlistId: 'w1', symbol: 'TCS'));
    registerFallbackValue(const RemoveStockFromWatchlistParams(watchlistId: 'w1', symbol: 'TCS'));
    registerFallbackValue(
      const ReorderWatchlistStocksParams(watchlistId: 'w1', oldIndex: 0, newIndex: 1),
    );
  });

  setUp(() {
    getWatchlists = _MockGetWatchlists();
    getStocks = _MockGetStocks();
    createWatchlist = _MockCreateWatchlist();
    renameWatchlist = _MockRenameWatchlist();
    deleteWatchlist = _MockDeleteWatchlist();
    addStock = _MockAddStock();
    removeStock = _MockRemoveStock();
    reorderStocks = _MockReorderStocks();

    when(() => getWatchlists(any())).thenAnswer((_) async => right(<Watchlist>[favourites]));
    when(() => getStocks(any())).thenAnswer((_) async => right(<Stock>[tcs]));
  });

  WatchlistBloc build() => WatchlistBloc(
        getWatchlists,
        getStocks,
        createWatchlist,
        renameWatchlist,
        deleteWatchlist,
        addStock,
        removeStock,
        reorderStocks,
      );

  blocTest<WatchlistBloc, WatchlistState>(
    'opening the screen loads watchlists and the stock universe',
    build: build,
    act: (WatchlistBloc bloc) => bloc.add(const WatchlistStarted()),
    expect: () => <Matcher>[
      isA<WatchlistLoading>(),
      isA<WatchlistLoaded>()
          .having((WatchlistLoaded state) => state.watchlists, 'watchlists', <Watchlist>[favourites])
          .having((WatchlistLoaded state) => state.stocks, 'stocks', <Stock>[tcs]),
    ],
  );

  blocTest<WatchlistBloc, WatchlistState>(
    'a load failure is shown as a message',
    build: build,
    setUp: () => when(() => getWatchlists(any()))
        .thenAnswer((_) async => left(const CacheFailure())),
    act: (WatchlistBloc bloc) => bloc.add(const WatchlistStarted()),
    expect: () => <Matcher>[isA<WatchlistLoading>(), isA<WatchlistFailure>()],
  );

  blocTest<WatchlistBloc, WatchlistState>(
    'creating a watchlist shows the new list',
    build: build,
    setUp: () {
      final created = Watchlist(id: 'w2', name: 'Long term', symbols: const <String>[]);
      when(() => createWatchlist(any()))
          .thenAnswer((_) async => right(<Watchlist>[favourites, created]));
    },
    act: (WatchlistBloc bloc) async {
      bloc.add(const WatchlistStarted());
      await Future<void>.delayed(Duration.zero);
      bloc.add(const WatchlistCreated('Long term'));
    },
    skip: 2,
    expect: () => <Matcher>[
      isA<WatchlistLoaded>().having(
        (WatchlistLoaded state) => state.watchlists,
        'watchlists',
        hasLength(2),
      ),
    ],
  );

  blocTest<WatchlistBloc, WatchlistState>(
    'a rejected action keeps the list and reports why',
    build: build,
    setUp: () => when(() => createWatchlist(any())).thenAnswer(
      (_) async => left(const InvalidInputFailure(InvalidInputReason.emptyName)),
    ),
    act: (WatchlistBloc bloc) async {
      bloc.add(const WatchlistStarted());
      await Future<void>.delayed(Duration.zero);
      bloc.add(const WatchlistCreated('   '));
    },
    skip: 2,
    expect: () => <Matcher>[
      isA<WatchlistLoaded>()
          .having((WatchlistLoaded state) => state.actionError, 'actionError', isNotNull)
          .having((WatchlistLoaded state) => state.watchlists, 'watchlists', hasLength(1)),
    ],
  );

  blocTest<WatchlistBloc, WatchlistState>(
    'a drag is handed to the reorder use case with both indexes',
    build: build,
    setUp: () => when(() => reorderStocks(any()))
        .thenAnswer((_) async => right(<Watchlist>[favourites])),
    act: (WatchlistBloc bloc) async {
      bloc.add(const WatchlistStarted());
      await Future<void>.delayed(Duration.zero);
      bloc.add(const WatchlistStockReordered(watchlistId: 'w1', oldIndex: 0, newIndex: 2));
    },
    skip: 2,
    verify: (_) {
      final captured =
          verify(() => reorderStocks(captureAny())).captured.single as ReorderWatchlistStocksParams;
      expect(captured.watchlistId, 'w1');
      expect(captured.oldIndex, 0);
      expect(captured.newIndex, 2);
    },
  );
}
