import 'package:hive_ce/hive.dart';

/// The on-device store every local data source reads and writes.
///
/// One Hive box holds the whole app document set: watchlists, the wallet, the
/// holdings and the order history. The box is opened once at start-up and
/// handed to the data sources through the dependency container, so nothing in
/// the app touches Hive directly.
abstract final class AppStorage {
  /// Name of the box. Changing it starts everyone from a clean first run.
  static const String boxName = 'trading_app';

  /// Key the watchlist document is stored under.
  static const String watchlistsKey = 'watchlists_v1';

  /// Key the portfolio document is stored under.
  static const String portfolioKey = 'portfolio_v1';

  /// Key the chosen theme mode is stored under.
  static const String themeModeKey = 'theme_mode_v1';

  /// Opens the box, or returns it when it is already open.
  static Future<Box<dynamic>> openBox() async {
    if (Hive.isBoxOpen(boxName)) return Hive.box<dynamic>(boxName);
    return Hive.openBox<dynamic>(boxName);
  }
}
