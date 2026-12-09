import 'package:hive_ce/hive.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/storage/app_storage.dart';
import '../../../../core/storage/hive_json.dart';
import '../models/portfolio_snapshot_model.dart';
import '../models/wallet_model.dart';
import 'portfolio_local_data_source.dart';

/// [PortfolioLocalDataSource] backed by a Hive box.
///
/// The wallet, the holdings and the order history are written together as one
/// document so a trade can never leave the three out of step, and the whole
/// document is small enough that a key-value box reads it in one go.
@LazySingleton(as: PortfolioLocalDataSource)
class HivePortfolioLocalDataSource implements PortfolioLocalDataSource {
  /// Creates the data source over the already opened [box].
  const HivePortfolioLocalDataSource(this._box);

  /// Cash the simulated account starts with: ten lakh rupees.
  static const int startingBalancePaise = 1000000 * 100;

  final Box<dynamic> _box;

  @override
  Future<PortfolioSnapshotModel> read() async {
    final raw = _box.get(AppStorage.portfolioKey);
    if (raw == null) {
      return const PortfolioSnapshotModel(
        wallet: WalletModel(balancePaise: startingBalancePaise),
        holdings: <Never>[],
        orders: <Never>[],
      );
    }
    try {
      return PortfolioSnapshotModel.fromJson(asStringKeyedMap(raw));
    } on FormatException {
      throw const CacheException();
    } on TypeError {
      throw const CacheException();
    }
  }

  @override
  Future<void> write(PortfolioSnapshotModel snapshot) async {
    try {
      await _box.put(AppStorage.portfolioKey, snapshot.toJson());
    } on HiveError {
      throw const PersistenceException('portfolio could not be saved');
    }
  }
}
