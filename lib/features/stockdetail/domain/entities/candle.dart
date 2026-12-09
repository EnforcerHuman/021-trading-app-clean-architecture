import 'package:equatable/equatable.dart';

/// One candlestick: the open, high, low and close of a run of ticks, plus the
/// volume that run traded.
///
/// Prices are integer paise, like everywhere else in the app, so a candle can
/// never disagree with the price shown beside it.
class Candle extends Equatable {
  /// Creates a candle.
  const Candle({
    required this.open,
    required this.high,
    required this.low,
    required this.close,
    required this.volume,
  });

  /// First price in the run, in paise.
  final int open;

  /// Highest price in the run, in paise.
  final int high;

  /// Lowest price in the run, in paise.
  final int low;

  /// Last price in the run, in paise.
  final int close;

  /// Shares traded during the run.
  final int volume;

  /// Whether the run closed at or above where it opened.
  bool get isUp => close >= open;

  @override
  List<Object?> get props => <Object?>[open, high, low, close, volume];
}
