/// Bounds and presets for the mock market-data feed.
///
/// The data layer uses them to clamp what the feed emits and the presentation
/// layer uses them to build the tick rate control, so both agree on one set of
/// numbers.
abstract final class MarketLimits {
  /// Slowest feed the debug control allows, in ticks per second.
  static const int minTickRate = 1;

  /// Fastest feed the debug control allows, in ticks per second.
  static const int maxTickRate = 200;

  /// Feed rate the app starts with, in ticks per second.
  static const int defaultTickRate = 10;

  /// Rate used by the stress button: five ticks per second per stock.
  static const int stressTickRate = 100;
}
