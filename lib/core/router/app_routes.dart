/// Every route in the app, in one place.
///
/// Screens push these paths instead of building strings inline, so a rename is
/// a single edit and no widget can drift from the router configuration.
abstract final class AppRoutes {
  /// Watchlists tab, the app's start destination.
  static const String watchlists = '/watchlists';

  /// Market tab: live prices for all ten stocks.
  static const String market = '/market';

  /// Holdings tab.
  static const String holdings = '/holdings';

  /// Orders tab.
  static const String orders = '/orders';

  /// Profile tab.
  static const String profile = '/profile';

  /// One of the profile's honest info screens.
  static String profileInfo(String slug) => '/profile/info/$slug';

  /// Pattern matching [profileInfo].
  static const String profileInfoPattern = '/profile/info/:slug';

  /// Stock detail for one symbol.
  static String stockDetail(String symbol) => '/stock/$symbol';

  /// Pattern matching [stockDetail].
  static const String stockDetailPattern = '/stock/:symbol';

  /// Trade ticket for one symbol. Only the symbol travels through the route,
  /// plus the optional side the detail screen's Sell or Buy button chose.
  static String ticket(String symbol, {String? side}) =>
      side == null ? '/ticket/$symbol' : '/ticket/$symbol?side=$side';

  /// Pattern matching [ticket].
  static const String ticketPattern = '/ticket/:symbol';

  /// Confirmation screen for a placed order, addressed by order id.
  static String confirmation(String orderId) => '/confirmation/$orderId';

  /// Pattern matching [confirmation].
  static const String confirmationPattern = '/confirmation/:orderId';
}
