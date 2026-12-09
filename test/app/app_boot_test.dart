import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trading_app/app.dart';
import 'package:trading_app/core/di/injection.dart';
import 'package:trading_app/core/router/app_router.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() async {
    await getIt.reset();
  });

  testWidgets('the real app boots on the watchlists tab', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await configureDependencies();

    await tester.pumpWidget(TradingApp(router: AppRouter.create()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Watchlists'), findsWidgets);
    expect(find.text('Market'), findsWidgets);
    expect(find.text('Favourites'), findsWidgets);
  });

  testWidgets('the first run watchlist shows its three seeded stocks', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await configureDependencies();

    await tester.pumpWidget(TradingApp(router: AppRouter.create()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('RELIANCE'), findsOneWidget);
    expect(find.text('TCS'), findsOneWidget);
    expect(find.text('INFY'), findsOneWidget);
  });
}
