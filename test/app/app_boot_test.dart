import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/app.dart';
import 'package:trading_app/core/di/injection.dart';
import 'package:trading_app/core/router/app_router.dart';
import 'package:trading_app/core/theme/theme_cubit.dart';
import 'package:hive_ce/hive.dart';

import '../helpers/hive_test_helper.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Hive opens a real box on disk, and real I/O cannot complete inside the
  // fake-async zone a widget test runs in, so it is opened once out here.
  setUpAll(() async {
    await openTestBox();
  });

  tearDown(() async {
    await getIt.reset();
  });

  testWidgets('the real app boots on the watchlists tab', (WidgetTester tester) async {
    await configureDependencies();

    await tester.pumpWidget(
      TradingApp(
        router: AppRouter.create(),
        themeCubit: ThemeCubit(getIt<Box<dynamic>>()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Watchlists'), findsWidgets);
    expect(find.text('Market'), findsWidgets);
    expect(find.text('Favourites'), findsWidgets);
  });

  testWidgets('the first run watchlist shows its three seeded stocks', (
    WidgetTester tester,
  ) async {
    await configureDependencies();

    await tester.pumpWidget(
      TradingApp(
        router: AppRouter.create(),
        themeCubit: ThemeCubit(getIt<Box<dynamic>>()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('RELIANCE'), findsOneWidget);
    expect(find.text('TCS'), findsOneWidget);
    expect(find.text('INFY'), findsOneWidget);
  });
}
