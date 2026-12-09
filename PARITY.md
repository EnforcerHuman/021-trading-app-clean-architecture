# Feature parity with the original app

The rebuild had to keep every behaviour of the first version while moving it onto Clean
Architecture. This table is the check: each row is a behaviour of the original app (in
`lib/core/money.dart`, `lib/data/*` and `lib/ui/*` of the old repo), where it lives now, and
whether anything changed.

## Money and maths

| Behaviour | Original | Now | Status |
| --- | --- | --- | --- |
| Amounts held as whole paise, never `double` | `Money.fmt(int paise)` helpers | `core/entities/money.dart` (`Money` entity) | Same rule, now a value object with `+`, `-`, `times`, comparisons |
| Indian digit grouping, e.g. `₹10,00,000.00` | `Money.fmt` | `Money.format()` | Identical output, covered by tests |
| Percentage from two amounts, rounded to basis points | `Money.pct(num, den)` | `Money.formatBasisPoints`, `Money.percentOfBasisPoints` | Same rounding (half away from zero) |
| Parse a rupee string typed by a person | `Money.parse` | `Money.tryParseRupees` | Same regex and rules |
| Signed formatting for gains | `Money.fmt(paise, signed: true)` | `Money.format(withSign: true)` | Identical |

## Market feed

| Behaviour | Original | Now | Status |
| --- | --- | --- | --- |
| Ten stocks, fixed universe | `data/market_feed.dart` | `MockMarketFeedDataSource` | Same ten symbols and starting prices |
| One price stream per symbol, so a row never shows another stock's tick | `ValueNotifier<Quote>` per symbol | Broadcast stream per symbol, exposed through `MarketRepository.watchQuote` | Same guarantee, now multi-listener (two watchlists, a holding and a ticket share one tick) |
| Ticks generated in 50 ms batches | `Timer.periodic(50ms)` | Same, with a carry so the requested rate is honoured exactly | Same |
| Configurable rate, 1-200 ticks/s, stress button at 100 | slider + `Stress` button | `MarketLimits`, `TickRateControl`, `MarketStressToggled` | Same numbers and the same toggle-back behaviour |
| Random walk in whole paise, 5 paise tick size | `_emitBatch` | `_emitTick` | Same |
| Coalesced rebuilds for aggregate screens | `FrameNotifier` at 250 ms | `WatchPositions` throttles ticks to 250 ms | Same interval |

## Watchlists

| Behaviour | Original | Now | Status |
| --- | --- | --- | --- |
| First run has "Favourites" with RELIANCE, TCS, INFY | `store.dart` seed | `SharedPreferencesWatchlistLocalDataSource._firstRunWatchlists` | Identical |
| Create, rename, delete a list | `AppStore` methods + dialogs | `CreateWatchlist`, `RenameWatchlist`, `DeleteWatchlist` + `WatchlistNameDialog` | Same, with blank-name validation in the use cases |
| Add a stock from a picker, remove a stock | `addToWatchlist`, `removeFromWatchlist` | `AddStockToWatchlist`, `RemoveStockFromWatchlist` + `StockPickerSheet` | Same; adding a duplicate is a no-op rather than a second row |
| Drag to reorder, keeping each row on its own price | `ReorderableListView` + index correction in the store | `ReorderWatchlistStocks` (correction in the use case) + `WatchlistSection` | Same behaviour, same correction, now unit-tested |
| Empty states ("No watchlists yet", no stocks in a list) | inline text | `AppEmptyState` via `WatchlistsView` | Same message, shared widget |
| Tap a row to open the ticket for that symbol | `onTap` push | `WatchlistRow.onTap` to ticket route | Same |
| Watchlists survive a restart | `SharedPreferences` JSON | `SharedPreferencesWatchlistLocalDataSource` (same key family, `watchlists_v1`) | Same, plus a cache so a session does not re-read disk |

## Ticket, wallet, holdings, orders

| Behaviour | Original | Now | Status |
| --- | --- | --- | --- |
| Buy or sell, side selector | `ticket_screen.dart` | `TicketBloc` + `TicketSideSelector` | Same |
| Quantity validated as you type: empty, text, negative, fractional, zero, too large | `store.dart` `validate` | `ValidateOrderQuantity` (same six reasons, same 1,000,000 cap) | Same rules, each with its own message |
| Order value uses the live price and follows ticks while the ticket is open | `Order value (at current LTP)` | `TicketReady.orderValue` recomputed on `TicketQuoteUpdated` | Same |
| Buy refused when the wallet cannot cover it, with the amounts shown | `Insufficient balance: need X, have Y` | `InsufficientBalanceFailure` + message | Same information |
| Sell refused when the shares are not held, showing what is held | `You hold N` | `InsufficientHoldingsFailure` + `heldQuantityLabel` | Same |
| Order executes at the price at submission, not the price on screen when the ticket opened | yes | `PlaceOrder` reads `getLastTradedPrice` at submit | Same, and covered by a test |
| Wallet balance in the app bar on every screen | `Wallet ₹...` | `WalletBloc` + `WalletBalanceText` in the shell app bar | Same |
| Starting balance ₹10,00,000 | `kStartingBalance` | `SharedPreferencesPortfolioLocalDataSource.startingBalancePaise` | Identical |
| Holdings with invested, current value, P&L per row and a portfolio total | `holdings_screen.dart` | `HoldingsBloc`, `HoldingsView`, `HoldingsSummaryCard` | Same figures; rows also show average cost |
| Sort holdings by P&L, symbol or value | `Sort:` control | `HoldingsSortBar` + `HoldingsBloc` sort state | Same three orders |
| Order history, newest first | `orders_screen.dart` | `OrdersBloc`, `OrdersView` | Same |
| Confirmation screen after an order | `Order confirmed` | `ConfirmationCubit`, `ConfirmationPage` | Same information (side, quantity, price, value, order id, time) |
| Portfolio, holdings and orders survive a restart | one JSON document in `SharedPreferences` | one JSON document (`portfolio_v1`), written atomically per trade | Same, and a test proves a restart keeps wallet, holding and history consistent |

## Deliberate differences

- State management is BLoC instead of `ChangeNotifier`/`AppScope`, and the store is reached
  through use cases instead of being passed down the tree. Behaviour is the same; the wiring is
  what the rules asked for.
- The watchlist store keeps a `portfolio_v1`/`watchlists_v1` key pair rather than the original
  key names, so the two apps do not share storage on a device that has both installed.
- Ticket wording is "Place order" with the side chosen above it, instead of separate
  "Place Buy order" / "Place Sell order" buttons.
- `AppStore.resetAll` existed in the original store but nothing in its UI called it, so the
  rebuild does not carry a reset action.
