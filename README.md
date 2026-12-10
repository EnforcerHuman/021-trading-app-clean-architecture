# 021 Trading App

A small trading app built for the 021 Flutter assignment: a live market list, watchlists,
a buy/sell ticket, holdings with live P&L and an order history, all running on a simulated
feed with no backend.

Built with Flutter and Clean Architecture (presentation / domain / data), BLoC for state,
`get_it` + `injectable` for dependency injection and `go_router` for navigation.

## Running it

```bash
flutter pub get
flutter run                # any connected device or emulator
```

If you change anything that is dependency-injected, regenerate the container:

```bash
dart run build_runner build --delete-conflicting-outputs
```

Checks:

```bash
flutter analyze
flutter test
```

## What the app does

**Market** - ten stocks, each ticking on its own price stream. A slider sets the feed rate
from 1 to 200 ticks per second and a stress button jumps straight to 100 ticks per second so
the list can be watched under load. The Load section below carries the measured numbers. Every price is an integer number of paise, so a price that
ticks thousands of times never drifts the way floating point would.

**Watchlists** - create, rename and delete lists; add stocks from a picker that lists all ten
and ticks off the ones already in the list; remove a stock;
drag to reorder. Each row follows its own symbol's stream, so reordering a row can never bind
it to another stock's price. Everything is saved on the device and comes back after a restart.
The first run starts with a "Favourites" list holding RELIANCE, TCS and INFY.

**Ticket** - buy or sell, with the quantity checked as you type (empty, text, negative,
fractional, zero and absurd sizes are each reported in their own words). The order value uses
the live price and the trade executes at the price at the moment of submission. A buy is
refused when the wallet cannot cover it and a sell is refused when the shares are not held.

**Holdings** - live P&L per holding and for the portfolio as a whole, sortable by P&L, symbol
or value. Positions are valued from the same streams the market screen uses, so a row and the
summary above it can never disagree.

**Orders** - every filled order, newest first, and a confirmation screen showing what was
bought or sold at which price.

The wallet starts at ₹10,00,000.

## Load

The realtime claim is measured, not asserted. `flutter test` prints these two lines:

```
FEED_STRESS rate=100/s window=2s totalTicks=193 ticksPerSecond=96.5 minPerSymbolPerSecond=6.5
MARKET_STRESS frames=240 rate=100/s median=0.03ms p95=4.03ms max=7.87ms
```

- The feed really does deliver the stress rate: 96.5 ticks a second across the ten stocks, and
  never fewer than 6.5 a second on the quietest symbol, so the assignment's "5+ ticks/sec per
  stock, 50+ overall" holds with room to spare.
- With the market screen open at that rate, every one of 240 frames was timed: median 0.03 ms,
  95th percentile about 4 ms, worst about 8 ms, against the 16.7 ms a 60 fps frame has. Those
  are widget-test harness numbers from a development machine, not device frame timings, and
  they move a little between runs.
- The test fails if the p95 goes above 50 ms, which is the guard against a change that starts
  rebuilding the whole list on every tick. Each row listens to its own symbol's stream, so a
  tick rebuilds one row.

## Architecture

```
lib/
  core/                    everything shared across features
    entities/              Money, PriceDirection
    error/                 exceptions (data layer) and failures (domain layer)
    usecases/              UseCase and StreamUseCase contracts
    network/               NetworkInfo
    router/                go_router routes and configuration
    theme/, constants/     colours, spacing, strings
    utils/                 clock, id generator, formatting, responsive sizing
    widgets/               shared loading, error, empty and flashing-price widgets
    di/                    get_it + injectable setup
  features/
    market/                stocks, quotes and the simulated feed
    watchlist/             named lists of symbols
    portfolio/             wallet, holdings, orders and the ticket
    home/                  the tab shell
```

Each feature has the same three layers:

- **domain** - entities, repository contracts and use cases. No Flutter import anywhere in
  this layer; it knows nothing about storage or widgets.
- **data** - models, data sources and the repository implementation. This is the only layer
  that knows a price comes from memory and a watchlist comes from the Hive box.
- **presentation** - BLoCs and widgets. Widgets never touch a repository; they dispatch
  events and rebuild from state.

Rules the code follows throughout:

- Every fallible operation returns `Either<Failure, T>`; failures are values, not exceptions,
  and exceptions are caught in exactly one place, the repository.
- BLoC only, no `setState` in feature code, no `BuildContext` reads of repositories.
- One widget class per file, pages stay small by composing widgets.
- All sizing goes through `AppResponsive`; no hardcoded colours, strings or dimensions in
  widgets.
- Comments explain why, not what.

## Tests

```bash
flutter test
```

140 tests across every layer:

- `core/entities/money_test.dart` - integer arithmetic, Indian digit grouping, parsing,
  rounding, percentage maths.
- `features/market/data/mock_market_feed_data_source_test.dart` - tick rate, per-symbol stream
  isolation, shared listeners, circuit band, clamping.
- `features/market/data/market_repository_impl_test.dart` - model mapping and failure mapping.
- `features/watchlist/domain/watchlist_usecases_test.dart` - create, rename, delete, add,
  remove and the reorder drop-index correction.
- `features/watchlist/data/watchlist_repository_impl_test.dart` - first-run defaults,
  persistence across instances, cache behaviour, corrupt data.
- `features/portfolio/domain/portfolio_usecases_test.dart` - quantity validation, order
  placement rules, cost basis on buys and sells, portfolio totals.
- `features/portfolio/data/portfolio_repository_impl_test.dart` - buy and sell settle the
  wallet, holdings and history together, refused trades change nothing, the portfolio
  survives a restart.
- `features/market/presentation/bloc/market_bloc_test.dart`,
  `features/watchlist/presentation/bloc/watchlist_bloc_test.dart` and
  `features/portfolio/presentation/bloc/ticket_bloc_test.dart` - bloc_test coverage of loading,
  failure, tick rate, stress mode, drag reorder, inline quantity errors and order submission.
- `features/watchlist/presentation/pages/watchlist_row_test.dart` - widget tests that a row
  shows its own symbol's price, follows a new tick and reports taps.
- `features/watchlist/presentation/pages/stock_picker_sheet_test.dart` - the picker lists all
  ten stocks, marks the ones already added and refuses to add one twice.
- `perf/market_stress_test.dart` - the load numbers below: ticks delivered at the stress rate
  and the time every frame takes on the market screen while it runs.

## Notes

- The feed is generated in memory (`MockMarketFeedDataSource`) behind the `MarketFeedDataSource`
  contract, so a real backend only needs a second implementation of that contract and a
  `MarketRepositoryImpl` that talks to it.
- `NetworkInfo` always reports online because there is nothing remote yet; the repositories
  already map a negative answer to `NetworkFailure`, so wiring a real connectivity check later
  needs no other change.
- Prices are integers of paise (`Money`), never `double`.
- The watchlist uses `ReorderableListView.onReorder`. Newer Flutter releases deprecate that
  callback in favour of `onReorderItem`, but the older one still works and the drop-index
  correction it needs already lives in `ReorderWatchlistStocks`, so moving over later is a
  one-line change in the widget.
- Toolchain: the app is built and tested on Flutter 3.50.2 stable (Dart 3.9), which is what
  `.github/workflows/release-apk.yml` pins. `pubspec.yaml` requires Dart `^3.9.2` and sets no
  Flutter version of its own.
