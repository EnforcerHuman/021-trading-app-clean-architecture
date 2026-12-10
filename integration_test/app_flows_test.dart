// End-to-end flows driven on a real Android emulator / iOS simulator.
//
// This is the device counterpart of the web QA pass: it starts the real app
// (real DI container, real Hive storage, real mock feed) and walks the flows the
// assignment mail asks for, asserting the user-visible outcome at each step.
// It prints "STEP ..." markers so the CI log reads as a checklist.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:trading_app/main.dart' as app;

void step(String name) {
  // ignore: avoid_print
  print('STEP $name');
}

Future<void> settle(WidgetTester tester, [int ms = 1200]) async {
  await tester.pump(const Duration(milliseconds: 120));
  await tester.pump(Duration(milliseconds: ms));
  await tester.pump(Duration(milliseconds: ms));
}

Future<void> enterQuantity(WidgetTester tester, String value) async {
  final field = find.byType(TextField).first;
  expect(field, findsOneWidget, reason: 'quantity field');
  await tester.tap(field);
  await settle(tester, 400);
  await tester.enterText(field, value);
  await settle(tester, 600);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('assignment flows end to end', (tester) async {
    await app.main();
    await settle(tester, 4000);

    step('01 app booted to the shell');
    expect(find.text('Watchlists'), findsWidgets, reason: 'shell tab');

    // Feature 1: a list to work in (fresh install starts with none).
    if (find.text('New watchlist').evaluate().isNotEmpty &&
        find.text('No watchlists yet').evaluate().isNotEmpty) {
      await tester.tap(find.text('New watchlist').first);
      await settle(tester);
      await tester.enterText(find.byType(TextField).first, 'QA list');
      await settle(tester, 500);
      await tester.tap(find.text('Save').first);
      await settle(tester);
    }
    step('02 watchlist available');

    // Picker shows the ten stocks, then add one.
    await tester.tap(find.text('Add stock').first);
    await settle(tester, 900);
    step('03 picker opened');
    expect(find.text('Add a stock'), findsWidgets, reason: 'picker title');
    for (final symbol in const <String>[
      'RELIANCE', 'TCS', 'INFY', 'HDFCBANK', 'ICICIBANK',
      'SBIN', 'ITC', 'LT', 'BHARTIARTL', 'AXISBANK',
    ]) {
      expect(find.text(symbol), findsWidgets, reason: 'picker lists $symbol');
    }
    step('04 picker lists all ten symbols');
    await tester.tap(find.text('TCS').first);
    await settle(tester, 1200);
    expect(find.text('TCS'), findsWidgets, reason: 'row added');
    step('05 stock added to the watchlist');

    // Feature 3: row tap opens the ticket pre-filled.
    await tester.tap(find.text('TCS').first);
    await settle(tester, 1500);
    expect(find.text('Quantity'), findsWidgets, reason: 'ticket opened');
    step('06 ticket opened from the watchlist row');

    // Validation: zero is blocked inline.
    await enterQuantity(tester, '0');
    expect(find.text('Quantity must be at least 1.'), findsWidgets, reason: 'zero blocked');
    step('07 zero quantity blocked with the inline error');

    // Validation: negative and fractional are blocked.
    await enterQuantity(tester, '-5');
    expect(find.text('Quantity cannot be negative.'), findsWidgets, reason: 'negative blocked');
    await enterQuantity(tester, '2.5');
    expect(find.text('Quantity must be a whole number.'), findsWidgets, reason: 'fractional blocked');
    step('08 negative and fractional quantities blocked');

    // Feature 3: a real buy to the confirmation.
    await enterQuantity(tester, '5');
    await tester.tap(find.text('Buy TCS').first);
    await settle(tester, 2500);
    expect(find.text('Order placed'), findsWidgets, reason: 'confirmation');
    step('09 buy executed, confirmation shown');

    // Feature 4: the holding appears with live P&L.
    await tester.tap(find.text('View holdings').first);
    await settle(tester, 2000);
    expect(find.text('Invested'), findsWidgets, reason: 'aggregate card');
    expect(find.text('TCS'), findsWidgets, reason: 'holding row');
    step('10 holding visible with the aggregate summary');

    // Feature 4: sell the whole holding, the row is removed.
    await tester.tap(find.text('TCS').first);
    await settle(tester, 1500);
    await tester.tap(find.text('Sell').first);
    await settle(tester, 800);
    await enterQuantity(tester, '5');
    await tester.tap(find.text('Sell TCS').first);
    await settle(tester, 2500);
    expect(find.text('Order placed'), findsWidgets, reason: 'sell confirmation');
    step('11 sell to zero executed');
    await tester.tap(find.text('View holdings').first);
    await settle(tester, 2000);
    expect(find.text('No holdings yet'), findsWidgets, reason: 'holding removed at zero');
    step('12 holding removed, empty state shown');

    // Feature 2: the feed controls on the market screen.
    await tester.tap(find.text('Market').first);
    await settle(tester, 1500);
    expect(find.text('Feed'), findsWidgets, reason: 'feed control');
    step('13 market screen with the feed control');
    await tester.tap(find.text('Stress').first);
    await settle(tester, 1500);
    expect(find.text('Normal'), findsWidgets, reason: 'stress toggled');
    step('14 stress tick rate engaged');

    // Feature 3: order history survived the flows.
    await tester.tap(find.text('Orders').first);
    await settle(tester, 1500);
    expect(find.text('Buy'), findsWidgets, reason: 'buy in order history');
    expect(find.text('Sell'), findsWidgets, reason: 'sell in order history');
    step('15 order history lists the buy and the sell');

    step('DONE all device flows passed');
  });
}
