import 'dart:convert';

import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/error/exceptions.dart';
import '../models/watchlist_model.dart';
import 'watchlist_local_data_source.dart';

/// [WatchlistLocalDataSource] backed by `shared_preferences`.
///
/// Watchlists are small and read once at start-up, which is exactly the case
/// `shared_preferences` is good at.
@LazySingleton(as: WatchlistLocalDataSource)
class SharedPreferencesWatchlistLocalDataSource implements WatchlistLocalDataSource {
  /// Creates the data source over an already loaded [preferences] store.
  const SharedPreferencesWatchlistLocalDataSource(this._preferences);

  static const String _key = 'watchlists_v1';

  static const List<WatchlistModel> _firstRunWatchlists = <WatchlistModel>[
    WatchlistModel(
      id: 'default',
      name: 'Favourites',
      symbols: <String>['RELIANCE', 'TCS', 'INFY'],
    ),
  ];

  final SharedPreferences _preferences;

  @override
  Future<List<WatchlistModel>> read() async {
    final raw = _preferences.getString(_key);
    if (raw == null) return _firstRunWatchlists;
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((dynamic item) => WatchlistModel.fromJson(item as Map<String, dynamic>))
          .toList(growable: false);
    } on FormatException {
      throw const CacheException();
    } on TypeError {
      throw const CacheException();
    }
  }

  @override
  Future<void> write(List<WatchlistModel> watchlists) async {
    final encoded = jsonEncode(
      watchlists.map((WatchlistModel model) => model.toJson()).toList(growable: false),
    );
    final didWrite = await _preferences.setString(_key, encoded);
    if (!didWrite) throw const PersistenceException('watchlists could not be saved');
  }
}
