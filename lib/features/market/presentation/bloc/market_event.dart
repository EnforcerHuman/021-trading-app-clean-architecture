import 'package:equatable/equatable.dart';

/// Everything that can happen to the market screen.
sealed class MarketEvent extends Equatable {
  const MarketEvent();

  @override
  List<Object?> get props => const <Object?>[];
}

/// The screen opened and needs the stock list and the current tick rate.
final class MarketStarted extends MarketEvent {
  /// Creates the event.
  const MarketStarted();
}

/// The person asked to try loading again after a failure.
final class MarketRetryRequested extends MarketEvent {
  /// Creates the event.
  const MarketRetryRequested();
}

/// The person moved the tick rate slider.
final class MarketTickRateChanged extends MarketEvent {
  /// Creates the event for [ticksPerSecond].
  const MarketTickRateChanged(this.ticksPerSecond);

  /// Requested ticks per second across all symbols.
  final int ticksPerSecond;

  @override
  List<Object?> get props => <Object?>[ticksPerSecond];
}

/// The person pressed the stress / normal button.
final class MarketStressToggled extends MarketEvent {
  /// Creates the event.
  const MarketStressToggled();
}

/// The feed reported a new tick rate, for example because another screen
/// changed it.
final class MarketTickRateUpdated extends MarketEvent {
  /// Creates the event for [ticksPerSecond].
  const MarketTickRateUpdated(this.ticksPerSecond);

  /// Ticks per second the feed is now emitting.
  final int ticksPerSecond;

  @override
  List<Object?> get props => <Object?>[ticksPerSecond];
}
