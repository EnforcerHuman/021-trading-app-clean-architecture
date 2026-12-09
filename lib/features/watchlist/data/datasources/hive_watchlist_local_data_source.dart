import 'package:hive_ce/hive.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/storage/app_storage.dart';
import '../../../../core/storage/hive_json.dart';
import '../models/watchlist_model.dart';
import 'watchlist_local_data_source.dart';

/// [WatchlistLocalDataSource] backed by a Hive box.
///
/// Watchlists are one small document read once at start-up and written on every
/// edit, which is what a key-value box is for. Storing the decoded document
/// rather than a JSON string means Hive hands back real lists and maps, so the
/// only encoding work left is key typing.
@LazySingleton(as: WatchlistLocalDataSource)
class HiveWatchlistLocalDataSource implements WatchlistLocalDataSource {
  /// Creates the data source over the already opened [box].
  const HiveWatchlistLocalDataSource(this._box);

  static const List<WatchlistModel> _firstRunWatchlists = <WatchlistModel>[
    WatchlistModel(
      id: 'default',
      name: 'Favourites',
      symbols: <String>['RELIANCE', 'TCS', 'INFY'],
    ),
  ];

  final Box<dynamic> _box;

  @override
  Future<List<WatchlistModel>> read() async {
    final raw = _box.get(AppStorage.watchlistsKey);
    if (raw == null) return _firstRunWatchlists;
    try {
      return (raw as List<dynamic>)
          .map((Object? item) => WatchlistModel.fromJson(asStringKeyedMap(item)))
          .toList(growable: false);
    } on FormatException {
      throw const CacheException();
    } on TypeError {
      throw const CacheException();
    }
  }

  @override
  Future<void> write(List<WatchlistModel> watchlists) async {
    final document =
        watchlists.map((WatchlistModel model) => model.toJson()).toList(growable: false);
    try {
      await _box.put(AppStorage.watchlistsKey, document);
    } on HiveError {
      throw const PersistenceException('watchlists could not be saved');
    }
  }
}
