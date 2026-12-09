import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:trading_app/core/error/exceptions.dart';
import 'package:trading_app/core/storage/app_storage.dart';
import 'package:trading_app/features/portfolio/data/datasources/hive_portfolio_local_data_source.dart';
import 'package:trading_app/features/portfolio/data/models/portfolio_snapshot_model.dart';
import 'package:trading_app/features/portfolio/data/models/wallet_model.dart';
import 'package:trading_app/features/watchlist/data/datasources/hive_watchlist_local_data_source.dart';
import 'package:trading_app/features/watchlist/data/models/watchlist_model.dart';

import '../../helpers/hive_test_helper.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Box<dynamic> box;

  setUp(() async {
    box = await openTestBox();
  });

  tearDownAll(closeTestHive);

  group('HiveWatchlistLocalDataSource', () {
    test('first run gives the seeded Favourites list', () async {
      final watchlists = await HiveWatchlistLocalDataSource(box).read();

      expect(watchlists, hasLength(1));
      expect(watchlists.single.name, 'Favourites');
      expect(watchlists.single.symbols, <String>['RELIANCE', 'TCS', 'INFY']);
    });

    test('a written list reads back through a new instance', () async {
      await HiveWatchlistLocalDataSource(box).write(<WatchlistModel>[
        const WatchlistModel(id: 'a', name: 'Momentum', symbols: <String>['SBIN', 'ITC']),
      ]);

      final watchlists = await HiveWatchlistLocalDataSource(box).read();

      expect(watchlists, hasLength(1));
      expect(watchlists.single.id, 'a');
      expect(watchlists.single.name, 'Momentum');
      expect(watchlists.single.symbols, <String>['SBIN', 'ITC']);
    });

    test('a value that is not a list becomes a CacheException', () async {
      await box.put(AppStorage.watchlistsKey, 'not json');

      expect(
        () => HiveWatchlistLocalDataSource(box).read(),
        throwsA(isA<CacheException>()),
      );
    });
  });

  group('HivePortfolioLocalDataSource', () {
    test('first run starts the wallet at ten lakh rupees', () async {
      final snapshot = await HivePortfolioLocalDataSource(box).read();

      expect(snapshot.wallet.balancePaise, HivePortfolioLocalDataSource.startingBalancePaise);
      expect(snapshot.holdings, isEmpty);
      expect(snapshot.orders, isEmpty);
    });

    test('a written snapshot reads back through a new instance', () async {
      await HivePortfolioLocalDataSource(box).write(
        const PortfolioSnapshotModel(
          wallet: WalletModel(balancePaise: 500000),
          holdings: <Never>[],
          orders: <Never>[],
        ),
      );

      final snapshot = await HivePortfolioLocalDataSource(box).read();

      expect(snapshot.wallet.balancePaise, 500000);
    });

    test('a document with the wrong shape becomes a CacheException', () async {
      await box.put(AppStorage.portfolioKey, <String, Object>{'wallet': 5});

      expect(
        () => HivePortfolioLocalDataSource(box).read(),
        throwsA(isA<CacheException>()),
      );
    });
  });
}
