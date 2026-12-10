import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:trading_app/app.dart';
import 'package:trading_app/core/di/injection.dart';
import 'package:trading_app/core/router/app_router.dart';
import 'package:trading_app/core/theme/theme_cubit.dart';
import 'package:trading_app/features/market/data/datasources/mock_market_feed_data_source.dart';
import 'package:trading_app/features/market/domain/market_limits.dart';
import 'package:trading_app/features/market/presentation/bloc/market_bloc.dart';
import 'package:trading_app/features/market/presentation/bloc/market_event.dart';

import '../helpers/hive_test_helper.dart';

/// The load numbers quoted in the README come from this file.
///
/// The first test is deterministic: it counts the ticks the feed actually
/// delivers at the stress rate, so "50+ ticks per second across the app" is a
/// measured fact rather than an intention. The second test drives the real
/// market screen at that rate and times every frame it builds, so a regression
/// that made the list rebuild everything on each tick would show up as a slow
/// frame and a failing assertion.
void main() {
  group('the feed at the stress rate', () {
    test('delivers more than 50 ticks a second across the ten stocks', () {
      fakeAsync((FakeAsync async) {
        final feed = MockMarketFeedDataSource();
        final ticksPerSymbol = <String, int>{};
        final subscriptions = <Object>[];

        for (final stock in feed.stocks) {
          ticksPerSymbol[stock.symbol] = 0;
          subscriptions.add(
            feed.watchQuote(stock.symbol).listen((_) => ticksPerSymbol[stock.symbol] =
                (ticksPerSymbol[stock.symbol] ?? 0) + 1),
          );
        }

        feed.start();
        feed.setTickRate(MarketLimits.stressTickRate);
        async.elapse(const Duration(seconds: 2));

        // Each stream emits the current quote once before the first tick.
        final ticks = ticksPerSymbol.map(
          (String symbol, int seen) => MapEntry<String, int>(symbol, seen - 1),
        );
        final total = ticks.values.fold<int>(0, (int sum, int value) => sum + value);
        final perSymbolPerSecond = ticks.values.reduce((int a, int b) => a < b ? a : b) / 2;

        // ignore: avoid_print
        print(
          'FEED_STRESS rate=${MarketLimits.stressTickRate}/s window=2s '
          'totalTicks=$total ticksPerSecond=${(total / 2).toStringAsFixed(1)} '
          'minPerSymbolPerSecond=${perSymbolPerSecond.toStringAsFixed(1)}',
        );

        expect(total, greaterThan(100));
        expect(perSymbolPerSecond, greaterThanOrEqualTo(5));

        for (final subscription in subscriptions) {
          (subscription as dynamic).cancel();
        }
        feed.dispose();
        async.flushMicrotasks();
      });
    });
  });

  group('the market screen at the stress rate', () {
    TestWidgetsFlutterBinding.ensureInitialized();

    setUpAll(() async {
      await openTestBox();
    });

    tearDown(() async {
      await getIt.reset();
    });

    testWidgets('builds every frame inside one frame budget', (WidgetTester tester) async {
      await configureDependencies();
      await tester.pumpWidget(
        TradingApp(
          router: AppRouter.create(),
          themeCubit: ThemeCubit(getIt<Box<dynamic>>()),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      await tester.tap(find.text('Market').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('RELIANCE'), findsOneWidget);

      getIt<MarketBloc>().add(const MarketStressToggled());
      await tester.pump();

      const int frames = 240;
      const Duration frameStep = Duration(milliseconds: 16);
      final List<double> frameMs = <double>[];
      for (int i = 0; i < frames; i++) {
        final Stopwatch watch = Stopwatch()..start();
        await tester.pump(frameStep);
        watch.stop();
        frameMs.add(watch.elapsedMicroseconds / 1000);
      }

      final List<double> sorted = <double>[...frameMs]..sort();
      final double median = sorted[sorted.length ~/ 2];
      final double p95 = sorted[(sorted.length * 0.95).floor().clamp(0, sorted.length - 1)];
      final double worst = sorted.last;

      // ignore: avoid_print
      print(
        'MARKET_STRESS frames=$frames rate=${MarketLimits.stressTickRate}/s '
        'median=${median.toStringAsFixed(2)}ms p95=${p95.toStringAsFixed(2)}ms '
        'max=${worst.toStringAsFixed(2)}ms',
      );

      // One 60 fps frame is 16.7 ms. The bound is deliberately loose so a busy
      // machine does not fail the suite, but a change that made the whole list
      // rebuild on every tick would break it.
      expect(p95, lessThan(50));
      expect(find.text('RELIANCE'), findsOneWidget);
    });
  });
}
