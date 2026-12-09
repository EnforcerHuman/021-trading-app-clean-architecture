import 'package:dartz/dartz.dart' show Either;

import '../../../../core/error/failures.dart';
import '../../../../core/utils/unit.dart';
import '../entities/watchlist.dart';

/// Stores the person's watchlists.
///
/// The repository only reads and writes; deciding what a valid watchlist looks
/// like belongs to the use cases.
abstract class WatchlistRepository {
  /// Every saved watchlist, in display order.
  Future<Either<Failure, List<Watchlist>>> getWatchlists();

  /// Replaces the saved watchlists with [watchlists].
  Future<Either<Failure, Unit>> saveWatchlists(List<Watchlist> watchlists);
}
