import '../models/watchlist_model.dart';

/// Reads and writes the person's watchlists on the device.
///
/// Implementations throw `CacheException` when stored data cannot be decoded
/// and `PersistenceException` when a write fails, so the repository can turn
/// both into domain failures.
abstract class WatchlistLocalDataSource {
  /// Every stored watchlist, or the first-run default when nothing is stored.
  Future<List<WatchlistModel>> read();

  /// Replaces the stored watchlists with [watchlists].
  Future<void> write(List<WatchlistModel> watchlists);
}
