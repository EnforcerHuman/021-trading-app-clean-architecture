import 'dart:async';

import 'package:injectable/injectable.dart';

import '../../../../core/usecases/usecase.dart';
import '../../../market/domain/entities/quote.dart';
import '../../../market/domain/repositories/market_repository.dart';
import '../entities/holding.dart';
import '../entities/position.dart';
import '../repositories/portfolio_repository.dart';

/// Values every holding at the live price and emits the result.
///
/// A position changes when the holdings change and when any held symbol ticks.
/// Ticks arrive many times a second, so emissions are throttled to four per
/// second: the P&L is still live to the eye, but the holdings list re-sorts at a
/// rate the UI can comfortably draw.
@injectable
class WatchPositions implements StreamUseCase<List<Position>, NoParams> {
  /// Creates the use case.
  const WatchPositions(this._portfolioRepository, this._marketRepository);

  /// Shortest gap between two emissions caused by price ticks.
  static const Duration throttleInterval = Duration(milliseconds: 250);

  final PortfolioRepository _portfolioRepository;
  final MarketRepository _marketRepository;

  @override
  Stream<List<Position>> call(NoParams params) {
    final controller = StreamController<List<Position>>();
    final quoteSubscriptions = <StreamSubscription<Quote>>[];
    final quotes = <String, Quote>{};
    var holdings = const <Holding>[];
    StreamSubscription<List<Holding>>? holdingsSubscription;
    Timer? throttle;
    var isClosed = false;

    void emit() {
      if (isClosed) return;
      controller.add(
        List<Position>.unmodifiable(
          holdings.map(
            (Holding holding) => Position(
              holding: holding,
              lastTradedPrice: quotes[holding.symbol]?.lastTradedPrice ?? holding.averageCost,
            ),
          ),
        ),
      );
    }

    void emitThrottled() {
      throttle ??= Timer(throttleInterval, () {
        throttle = null;
        emit();
      });
    }

    Future<void> subscribeToQuotes() async {
      for (final subscription in quoteSubscriptions) {
        await subscription.cancel();
      }
      quoteSubscriptions.clear();
      for (final holding in holdings) {
        quoteSubscriptions.add(
          _marketRepository.watchQuote(holding.symbol).listen((Quote quote) {
            quotes[quote.symbol] = quote;
            emitThrottled();
          }),
        );
      }
    }

    controller.onListen = () {
      holdingsSubscription = _portfolioRepository.watchHoldings().listen(
        (List<Holding> next) {
          holdings = next;
          unawaited(subscribeToQuotes());
          emit();
        },
        onError: controller.addError,
      );
    };

    controller.onCancel = () async {
      isClosed = true;
      throttle?.cancel();
      await holdingsSubscription?.cancel();
      for (final subscription in quoteSubscriptions) {
        await subscription.cancel();
      }
    };

    return controller.stream;
  }
}
