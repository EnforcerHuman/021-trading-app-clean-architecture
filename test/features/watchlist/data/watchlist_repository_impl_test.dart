// dartz helpers (left/right) infer their type from the expect matcher context,
// which the analyzer cannot see through in tests.
// ignore_for_file: inference_failure_on_function_invocation
import 'package:dartz/dartz.dart' show left;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trading_app/core/error/exceptions.dart';
import 'package:trading_app/core/error/failures.dart';
import 'package:trading_app/features/watchlist/data/datasources/shared_preferences_watchlist_local_data_source.dart';
import 'package:trading_app/features/watchlist/data/datasources/watchlist_local_data_source.dart';
import 'package:trading_app/features/watchlist/data/models/watchlist_model.dart';
import 'package:trading_app/features/watchlist/data/repositories/watchlist_repository_impl.dart';
import 'package:trading_app/features/watchlist/domain/entities/watchlist.dart';

class _MockLocalDataSource extends Mock implements WatchlistLocalDataSource {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('with shared preferences', () {
    setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

    test('first run gives one Favourites watchlist with three stocks', () async {
      final preferences = await SharedPreferences.getInstance();
      final repository = WatchlistRepositoryImpl(
        SharedPreferencesWatchlistLocalDataSource(preferences),
      );

      final result = await repository.getWatchlists();

      result.fold(
        (failure) => fail('expected a right, got $failure'),
        (watchlists) {
          expect(watchlists, hasLength(1));
          expect(watchlists.single.name, 'Favourites');
          expect(watchlists.single.symbols, <String>['RELIANCE', 'TCS', 'INFY']);
        },
      );
    });

    test('a saved change survives a new repository instance', () async {
      final preferences = await SharedPreferences.getInstance();
      final first = WatchlistRepositoryImpl(
        SharedPreferencesWatchlistLocalDataSource(preferences),
      );
      await first.saveWatchlists(<Watchlist>[
        Watchlist(id: 'default', name: 'Core', symbols: <String>['SBIN']),
      ]);

      final second = WatchlistRepositoryImpl(
        SharedPreferencesWatchlistLocalDataSource(preferences),
      );
      final result = await second.getWatchlists();

      result.fold(
        (failure) => fail('expected a right, got $failure'),
        (watchlists) {
          expect(watchlists.single.name, 'Core');
          expect(watchlists.single.symbols, <String>['SBIN']);
        },
      );
    });

    test('undecodable stored data becomes a CacheFailure', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{'watchlists_v1': 'not json'});
      final preferences = await SharedPreferences.getInstance();
      final repository = WatchlistRepositoryImpl(
        SharedPreferencesWatchlistLocalDataSource(preferences),
      );

      expect(await repository.getWatchlists(), left(const CacheFailure()));
    });
  });

  group('failure mapping', () {
    late _MockLocalDataSource localDataSource;
    late WatchlistRepositoryImpl repository;

    setUp(() {
      localDataSource = _MockLocalDataSource();
      repository = WatchlistRepositoryImpl(localDataSource);
    });

    test('maps a cache exception on read', () async {
      when(() => localDataSource.read()).thenThrow(const CacheException());

      expect(await repository.getWatchlists(), left(const CacheFailure()));
    });

    test('maps a persistence exception on read', () async {
      when(() => localDataSource.read()).thenThrow(const PersistenceException('disk'));

      expect(await repository.getWatchlists(), left(const PersistenceFailure()));
    });

    test('maps a persistence exception on write', () async {
      when(() => localDataSource.write(any())).thenThrow(const PersistenceException('disk'));

      expect(
        await repository.saveWatchlists(<Watchlist>[
          Watchlist(id: 'w1', name: 'Core', symbols: const <String>[]),
        ]),
        left(const PersistenceFailure()),
      );
    });

    test('reads storage once and serves later reads from the cache', () async {
      when(() => localDataSource.read()).thenAnswer(
        (_) async => <WatchlistModel>[
          const WatchlistModel(id: 'w1', name: 'Core', symbols: <String>['TCS']),
        ],
      );

      await repository.getWatchlists();
      await repository.getWatchlists();

      verify(() => localDataSource.read()).called(1);
    });

    test('a save refreshes the cache without another read', () async {
      when(() => localDataSource.read()).thenAnswer((_) async => <WatchlistModel>[]);
      when(() => localDataSource.write(any())).thenAnswer((_) async {});

      await repository.getWatchlists();
      await repository.saveWatchlists(<Watchlist>[
        Watchlist(id: 'w1', name: 'Core', symbols: const <String>['TCS']),
      ]);
      final result = await repository.getWatchlists();

      result.fold(
        (failure) => fail('expected a right, got $failure'),
        (watchlists) => expect(watchlists.single.name, 'Core'),
      );
      verify(() => localDataSource.read()).called(1);
    });
  });

  group('WatchlistModel', () {
    test('round trips through JSON', () {
      const model = WatchlistModel(
        id: 'w1',
        name: 'Favourites',
        symbols: <String>['RELIANCE', 'TCS'],
      );

      final decoded = WatchlistModel.fromJson(model.toJson());

      expect(decoded.id, model.id);
      expect(decoded.name, model.name);
      expect(decoded.symbols, model.symbols);
    });

    test('converts to and from the entity', () {
      final entity = Watchlist(id: 'w1', name: 'Core', symbols: <String>['INFY']);

      final model = WatchlistModel.fromEntity(entity);

      expect(model.toEntity(), entity);
    });
  });

  group('Watchlist entity', () {
    test('is immutable and never duplicates a symbol', () {
      final watchlist = Watchlist(id: 'w1', name: 'Core', symbols: <String>['TCS']);

      expect(watchlist.withSymbol('TCS').symbols, <String>['TCS']);
      expect(watchlist.withSymbol('INFY').symbols, <String>['TCS', 'INFY']);
      expect(watchlist.withoutSymbol('TCS').symbols, isEmpty);
      expect(
        () => watchlist.symbols.add('SBIN'),
        throwsA(isA<UnsupportedError>()),
      );
    });

    test('moves a symbol without touching the original', () {
      final watchlist = Watchlist(
        id: 'w1',
        name: 'Core',
        symbols: <String>['A', 'B', 'C'],
      );

      final moved = watchlist.withSymbolMoved(from: 0, to: 2);

      expect(moved.symbols, <String>['B', 'C', 'A']);
      expect(watchlist.symbols, <String>['A', 'B', 'C']);
    });
  });
}
