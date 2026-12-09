import '../models/portfolio_snapshot_model.dart';

/// Reads and writes the portfolio document on the device.
///
/// Implementations throw `CacheException` when stored data cannot be decoded
/// and `PersistenceException` when a write fails.
abstract class PortfolioLocalDataSource {
  /// The stored portfolio, or a fresh one with the starting balance.
  Future<PortfolioSnapshotModel> read();

  /// Replaces the stored portfolio with [snapshot].
  Future<void> write(PortfolioSnapshotModel snapshot);
}
