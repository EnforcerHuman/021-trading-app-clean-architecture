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

  /// Trade ticket for one symbol. Only the symbol travels through the route.
  static String ticket(String symbol) => '/ticket/$symbol';

  /// Pattern matching [ticket].
  static const String ticketPattern = '/ticket/:symbol';

  /// Confirmation screen for a placed order, addressed by order id.
  static String confirmation(String orderId) => '/confirmation/$orderId';

  /// Pattern matching [confirmation].
  static const String confirmationPattern = '/confirmation/:orderId';
}
