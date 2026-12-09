import '../models/quote_model.dart';
import '../models/stock_model.dart';

/// Raw access to the market-data feed.
///
/// The feed is the only producer of prices in the app. It hands out one stream
/// per symbol so a widget that follows a single stock is never woken by another
/// stock's tick.
abstract class MarketFeedDataSource {
  /// The stocks the feed carries, in display order.
  List<StockModel> get stocks;

  /// The most recent quote for [symbol].
  ///
  /// Throws `UnknownSymbolException` when the feed does not carry [symbol].
  QuoteModel latestQuote(String symbol);

  /// Quotes for [symbol], starting with the current one.
  ///
  /// Throws `UnknownSymbolException` (as a stream error) for unknown symbols.
  Stream<QuoteModel> watchQuote(String symbol);

  /// Ticks per second the feed currently emits across all symbols.
  int get tickRate;

  /// Emits whenever [tickRate] changes.
  Stream<int> watchTickRate();

  /// Changes the tick rate, clamped to the supported range.
  void setTickRate(int ticksPerSecond);

  /// Starts emitting ticks.
  void start();

  /// Stops the feed and closes its streams.
  void dispose();
}
