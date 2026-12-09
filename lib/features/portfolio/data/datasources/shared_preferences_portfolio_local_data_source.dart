import 'dart:convert';

import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/error/exceptions.dart';
import '../models/portfolio_snapshot_model.dart';
import '../models/wallet_model.dart';
import 'portfolio_local_data_source.dart';

/// [PortfolioLocalDataSource] backed by `shared_preferences`.
@LazySingleton(as: PortfolioLocalDataSource)
class SharedPreferencesPortfolioLocalDataSource implements PortfolioLocalDataSource {
  /// Creates the data source over an already loaded [preferences] store.
  const SharedPreferencesPortfolioLocalDataSource(this._preferences);

  /// Cash the simulated account starts with: ten lakh rupees.
  static const int startingBalancePaise = 1000000 * 100;

  static const String _key = 'portfolio_v1';

  final SharedPreferences _preferences;

  @override
  Future<PortfolioSnapshotModel> read() async {
    final raw = _preferences.getString(_key);
    if (raw == null) {
      return const PortfolioSnapshotModel(
        wallet: WalletModel(balancePaise: startingBalancePaise),
        holdings: <Never>[],
        orders: <Never>[],
      );
    }
    try {
      return PortfolioSnapshotModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on FormatException {
      throw const CacheException();
    } on TypeError {
      throw const CacheException();
    }
  }

  @override
  Future<void> write(PortfolioSnapshotModel snapshot) async {
    final didWrite = await _preferences.setString(_key, jsonEncode(snapshot.toJson()));
    if (!didWrite) throw const PersistenceException('portfolio could not be saved');
  }
}
