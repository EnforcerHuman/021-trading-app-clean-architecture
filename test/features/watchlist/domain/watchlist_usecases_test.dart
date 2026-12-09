// dartz helpers (left/right) infer their type from the expect matcher context,
// which the analyzer cannot see through in tests.
// ignore_for_file: inference_failure_on_function_invocation
import 'package:dartz/dartz.dart' show left, right;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:trading_app/core/error/failures.dart';
import 'package:trading_app/core/usecases/usecase.dart';
import 'package:trading_app/core/utils/id_generator.dart';
import 'package:trading_app/core/utils/unit.dart';
import 'package:trading_app/features/watchlist/domain/entities/watchlist.dart';
import 'package:trading_app/features/watchlist/domain/repositories/watchlist_repository.dart';
import 'package:trading_app/features/watchlist/domain/usecases/add_stock_to_watchlist.dart';
import 'package:trading_app/features/watchlist/domain/usecases/create_watchlist.dart';
import 'package:trading_app/features/watchlist/domain/usecases/delete_watchlist.dart';
import 'package:trading_app/features/watchlist/domain/usecases/get_watchlists.dart';
import 'package:trading_app/features/watchlist/domain/usecases/remove_stock_from_watchlist.dart';
import 'package:trading_app/features/watchlist/domain/usecases/rename_watchlist.dart';
import 'package:trading_app/features/watchlist/domain/usecases/reorder_watchlist_stocks.dart';

class _MockWatchlistRepository extends Mock implements WatchlistRepository {}

class _MockIdGenerator extends Mock implements IdGenerator {}

void main() {
  late _MockWatchlistRepository repository;
  late _MockIdGenerator idGenerator;

  Watchlist favourites({List<String> symbols = const <String>['RELIANCE', 'TCS', 'INFY']}) =>
      Watchlist(id: 'w1', name: 'Favourites', symbols: symbols);

  setUp(() {
    repository = _MockWatchlistRepository();
    idGenerator = _MockIdGenerator();
    when(() => repository.getWatchlists())
        .thenAnswer((_) async => right(<Watchlist>[favourites()]));
    when(() => repository.saveWatchlists(any())).thenAnswer((_) async => right(const Unit()));
  });

  group('GetWatchlists', () {
    test('returns what the repository holds', () async {
      final result = await GetWatchlists(repository).call(const NoParams());

      result.fold(
        (failure) => fail('expected a right, got $failure'),
        (watchlists) => expect(watchlists.single.name, 'Favourites'),
      );
    });

    test('passes a read failure through', () async {
      when(() => repository.getWatchlists())
          .thenAnswer((_) async => left(const PersistenceFailure()));

      expect(await GetWatchlists(repository).call(const NoParams()),
          left(const PersistenceFailure()));
    });
  });

  group('CreateWatchlist', () {
    test('appends a trimmed, empty watchlist and saves it', () async {
      when(() => idGenerator.next()).thenReturn('w2');

      final result = await CreateWatchlist(repository, idGenerator)
          .call(const CreateWatchlistParams(name: '  Long term  '));

      result.fold(
        (failure) => fail('expected a right, got $failure'),
        (watchlists) {
          expect(watchlists, hasLength(2));
          expect(watchlists.last.id, 'w2');
          expect(watchlists.last.name, 'Long term');
          expect(watchlists.last.symbols, isEmpty);
        },
      );
      verify(() => repository.saveWatchlists(any())).called(1);
    });

    test('rejects a blank name without saving', () async {
      final result = await CreateWatchlist(repository, idGenerator)
          .call(const CreateWatchlistParams(name: '   '));

      expect(result, left(const InvalidInputFailure(InvalidInputReason.emptyName)));
      verifyNever(() => repository.saveWatchlists(any()));
    });

    test('returns the save failure', () async {
      when(() => idGenerator.next()).thenReturn('w2');
      when(() => repository.saveWatchlists(any()))
          .thenAnswer((_) async => left(const PersistenceFailure()));

      final result = await CreateWatchlist(repository, idGenerator)
          .call(const CreateWatchlistParams(name: 'Long term'));

      expect(result, left(const PersistenceFailure()));
    });
  });

  group('RenameWatchlist', () {
    test('renames the matching watchlist only', () async {
      final result = await RenameWatchlist(repository)
          .call(const RenameWatchlistParams(watchlistId: 'w1', name: 'Core'));

      result.fold(
        (failure) => fail('expected a right, got $failure'),
        (watchlists) => expect(watchlists.single.name, 'Core'),
      );
    });

    test('rejects a blank name', () async {
      expect(
        await RenameWatchlist(repository)
            .call(const RenameWatchlistParams(watchlistId: 'w1', name: ' ')),
        left(const InvalidInputFailure(InvalidInputReason.emptyName)),
      );
    });

    test('reports a missing watchlist', () async {
      expect(
        await RenameWatchlist(repository)
            .call(const RenameWatchlistParams(watchlistId: 'nope', name: 'Core')),
        left(const WatchlistNotFoundFailure('nope')),
      );
    });
  });

  group('DeleteWatchlist', () {
    test('removes the watchlist and saves the rest', () async {
      final result = await DeleteWatchlist(repository)
          .call(const DeleteWatchlistParams(watchlistId: 'w1'));

      result.fold(
        (failure) => fail('expected a right, got $failure'),
        (watchlists) => expect(watchlists, isEmpty),
      );
    });

    test('reports a missing watchlist', () async {
      expect(
        await DeleteWatchlist(repository)
            .call(const DeleteWatchlistParams(watchlistId: 'nope')),
        left(const WatchlistNotFoundFailure('nope')),
      );
    });
  });

  group('AddStockToWatchlist', () {
    test('appends the symbol to the end', () async {
      final result = await AddStockToWatchlist(repository)
          .call(const AddStockToWatchlistParams(watchlistId: 'w1', symbol: 'SBIN'));

      result.fold(
        (failure) => fail('expected a right, got $failure'),
        (watchlists) =>
            expect(watchlists.single.symbols, <String>['RELIANCE', 'TCS', 'INFY', 'SBIN']),
      );
    });

    test('does not duplicate a symbol or save again', () async {
      final result = await AddStockToWatchlist(repository)
          .call(const AddStockToWatchlistParams(watchlistId: 'w1', symbol: 'TCS'));

      result.fold(
        (failure) => fail('expected a right, got $failure'),
        (watchlists) => expect(watchlists.single.symbols, hasLength(3)),
      );
      verifyNever(() => repository.saveWatchlists(any()));
    });

    test('reports a missing watchlist', () async {
      expect(
        await AddStockToWatchlist(repository)
            .call(const AddStockToWatchlistParams(watchlistId: 'nope', symbol: 'SBIN')),
        left(const WatchlistNotFoundFailure('nope')),
      );
    });
  });

  group('RemoveStockFromWatchlist', () {
    test('removes only the requested symbol', () async {
      final result = await RemoveStockFromWatchlist(repository)
          .call(const RemoveStockFromWatchlistParams(watchlistId: 'w1', symbol: 'TCS'));

      result.fold(
        (failure) => fail('expected a right, got $failure'),
        (watchlists) => expect(watchlists.single.symbols, <String>['RELIANCE', 'INFY']),
      );
    });
  });

  group('ReorderWatchlistStocks', () {
    test('moves a row down with the drop index correction', () async {
      final result = await ReorderWatchlistStocks(repository).call(
        const ReorderWatchlistStocksParams(watchlistId: 'w1', oldIndex: 0, newIndex: 2),
      );

      result.fold(
        (failure) => fail('expected a right, got $failure'),
        (watchlists) => expect(watchlists.single.symbols, <String>['TCS', 'RELIANCE', 'INFY']),
      );
    });

    test('moves a row up without correction', () async {
      final result = await ReorderWatchlistStocks(repository).call(
        const ReorderWatchlistStocksParams(watchlistId: 'w1', oldIndex: 2, newIndex: 0),
      );

      result.fold(
        (failure) => fail('expected a right, got $failure'),
        (watchlists) => expect(watchlists.single.symbols, <String>['INFY', 'RELIANCE', 'TCS']),
      );
    });

    test('ignores a drop that changes nothing', () async {
      final result = await ReorderWatchlistStocks(repository).call(
        const ReorderWatchlistStocksParams(watchlistId: 'w1', oldIndex: 1, newIndex: 2),
      );

      result.fold(
        (failure) => fail('expected a right, got $failure'),
        (watchlists) => expect(watchlists.single.symbols, <String>['RELIANCE', 'TCS', 'INFY']),
      );
      verifyNever(() => repository.saveWatchlists(any()));
    });

    test('reports a missing watchlist', () async {
      expect(
        await ReorderWatchlistStocks(repository).call(
          const ReorderWatchlistStocksParams(watchlistId: 'nope', oldIndex: 0, newIndex: 1),
        ),
        left(const WatchlistNotFoundFailure('nope')),
      );
    });
  });
}
