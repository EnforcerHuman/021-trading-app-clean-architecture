/// Every piece of user facing copy in the app.
///
/// Keeping strings here means widgets never hardcode text, so copy can change
/// in one place and the app can be localised later without touching the UI.
abstract final class AppStrings {
  // Shell
  static const String appTitle = '021 Trading';
  static const String tabWatchlists = 'Watchlists';
  static const String tabMarket = 'Market';
  static const String tabHoldings = 'Holdings';
  static const String tabOrders = 'Orders';
  static const String walletLabel = 'Wallet';

  // Market
  static const String marketTitle = 'Market';
  static const String feedLabel = 'Feed';
  static const String ticksPerSecondSuffix = 'ticks/s';
  static const String stressLabel = 'Stress';
  static const String normalLabel = 'Normal';
  static const String lastTradedPriceShort = 'LTP';

  // Watchlists
  static const String watchlistsTitle = 'Watchlists';
  static const String newWatchlist = 'New watchlist';
  static const String renameWatchlist = 'Rename watchlist';
  static const String deleteWatchlist = 'Delete watchlist';
  static const String addStock = 'Add stock';
  static const String watchlistNameLabel = 'Watchlist name';
  static const String stockPickerTitle = 'Add a stock';
  static const String emptyWatchlistsTitle = 'No watchlists yet';
  static const String emptyWatchlistsBody =
      'Create a watchlist to follow live prices for the stocks you care about.';
  static const String emptyWatchlistTitle = 'No stocks yet';
  static const String emptyWatchlistBody =
      'Add stocks from the picker to see their live prices here.';

  // Ticket
  static const String ticketTitle = 'Trade';
  static const String buy = 'Buy';
  static const String sell = 'Sell';
  static const String quantityLabel = 'Quantity';
  static const String quantityHint = 'Whole shares, e.g. 10';
  static const String orderValueLabel = 'Order value';
  static const String availableBalanceLabel = 'Available';
  static const String heldQuantityLabel = 'You hold';
  static const String placeOrder = 'Place order';
  static const String placingOrder = 'Placing order';
  static const String orderValueShort = 'Value';

  // Holdings
  static const String holdingsTitle = 'Holdings';
  static const String investedLabel = 'Invested';
  static const String currentValueLabel = 'Current';
  static const String totalPnlLabel = 'Total P&L';
  static const String sortLabel = 'Sort';
  static const String sortByPnl = 'P&L';
  static const String sortBySymbol = 'Symbol';
  static const String sortByValue = 'Value';
  static const String averageCostShort = 'Avg';
  static const String emptyHoldingsTitle = 'No holdings yet';
  static const String emptyHoldingsBody =
      'Buy a stock and it will show up here with live P&L.';

  // Orders
  static const String ordersTitle = 'Orders';
  static const String emptyOrdersTitle = 'No orders yet';
  static const String emptyOrdersBody = 'Orders you place will be listed here.';

  // Confirmation
  static const String confirmationTitle = 'Order placed';
  static const String viewHoldings = 'View holdings';
  static const String backToMarket = 'Back to market';
  static const String orderIdLabel = 'Order id';
  static const String executedAtLabel = 'Executed at';
  static const String priceLabel = 'Price';
  static const String sideLabel = 'Side';

  // Shared actions
  /// Placeholder shown where a value has not arrived yet.
  static const String emptyValue = '—';

  /// Exchange tag shown next to the symbol.
  static const String exchangeTag = 'NSE';

  /// Short label for the quantity stepper.
  static const String quantityShort = 'Qty';

  /// Label for the order type row.
  static const String orderTypeLabel = 'Order type';

  /// The only order type the app places.
  static const String marketOrderType = 'Market';

  /// Label for the cash available to trade.
  static const String availableMarginLabel = 'Available margin';

  /// Call to action on the ticket, for the buy side.
  static String buyFor(String symbol) => 'Buy $symbol';

  /// Call to action on the ticket, for the sell side.
  static String sellFor(String symbol) => 'Sell $symbol';

  /// Badge that marks a price as live rather than delayed.
  static const String liveBadge = 'LIVE';

  static const String cancel = 'Cancel';
  static const String save = 'Save';
  static const String delete = 'Delete';
  static const String retry = 'Retry';
  static const String somethingWentWrong = 'Something went wrong';

  // Errors
  static const String errorNetwork = 'No connection. Try again.';
  static const String errorStorage = 'Could not read or save your data. Try again.';
  static const String errorWatchlistMissing = 'That watchlist no longer exists.';
  static const String errorOrderMissing = 'That order could not be found.';
  static const String errorEmptyWatchlistName = 'Enter a name for the watchlist.';
  static const String errorEmptyQuantity = 'Enter a quantity.';
  static const String errorQuantityNotANumber = 'Quantity must be a number.';
  static const String errorQuantityNegative = 'Quantity cannot be negative.';
  static const String errorQuantityFractional = 'Quantity must be a whole number.';
  static const String errorQuantityZero = 'Quantity must be at least 1.';
  static const String errorQuantityTooLarge = 'Quantity is too large.';
  static const String errorTickRateRange = 'Tick rate must be between 1 and 200.';
  static const String errorUnknownSymbol = 'That stock is not available.';

  /// Message shown when the balance cannot cover an order.
  static String insufficientBalance(String required, String available) =>
      'Not enough balance: need $required, you have $available.';

  /// Message shown when a sell order exceeds the held quantity.
  static String insufficientHoldings(String symbol, int heldQuantity) =>
      'You hold only $heldQuantity $symbol.';

  /// Row subtitle for a holding: `12 @ ₹1,234.50`.
  static String holdingSubtitle(int quantity, String averageCost) =>
      '$quantity @ $averageCost';

  /// P&L figure followed by its percentage: `+₹1,200.00 (+4.10%)`.
  static String amountWithPercent(String amount, String percent) => '$amount ($percent)';

  /// Value shown next to the LTP label: `LTP ₹1,234.50`.
  static String ltp(String amount) => '$lastTradedPriceShort $amount';

  /// Wallet chip in the app bar: `Wallet ₹9,95,000.00`.
  static String walletAmount(String amount) => '$walletLabel $amount';

  /// Tick rate control label: `Feed 50 ticks/s`.
  static String feedRate(int ticksPerSecond) => '$feedLabel $ticksPerSecond $ticksPerSecondSuffix';

  /// Ticket title with the symbol: `Trade · RELIANCE`.
  static String ticketTitleFor(String symbol) => '$ticketTitle · $symbol';

  /// Confirmation headline: `BUY 10 RELIANCE`.
  static String confirmationHeadline(String side, int quantity, String symbol) =>
      '${side.toUpperCase()} $quantity $symbol';

  /// Number of stocks in a watchlist: `3 stocks`.
  static String stockCount(int count) => count == 1 ? '1 stock' : '$count stocks';

  /// Snackbar shown when a stock is added to a watchlist.
  static String addedToWatchlist(String symbol, String watchlistName) =>
      '$symbol added to $watchlistName';

  /// Snackbar shown when a stock is already in a watchlist.
  static String alreadyInWatchlist(String symbol) => '$symbol is already in this watchlist';

  /// Title of the delete confirmation dialog.
  static String deleteWatchlistQuestion(String name) => 'Delete "$name"?';
}
