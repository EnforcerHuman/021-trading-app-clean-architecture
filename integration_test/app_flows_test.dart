// End-to-end flows driven on a real Android emulator / iOS simulator.
//
// Starts the real app (real DI container, real Hive storage, real mock feed) and
// walks the flows the assignment mail asks for. Every step prints the visible
// text of the screen, so a failure in CI says which screen it was on.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:trading_app/main.dart' as app;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> shot(String name) async {
    try {
      await binding.takeScreenshot(name);
      print('SHOT $name');
    } catch (error) {
      print('SHOT-FAILED $name $error');
    }
  }

  Future<void> settle(WidgetTester tester, [int ms = 1200]) async {
    await tester.pump(const Duration(milliseconds: 120));
    await tester.pump(Duration(milliseconds: ms));
    await tester.pump(Duration(milliseconds: ms));
  }

  void mark(String name) => print('STEP $name');

  Future<void> dump(WidgetTester tester, String where) async {
    final texts = <String>[];
    for (final element in find.byType(Text).evaluate()) {
      final widget = element.widget as Text;
      final value = widget.data;
      if (value != null && value.trim().isNotEmpty) texts.add(value.trim());
    }
    print('SCREEN[$where] ${texts.join(" | ")}');
  }

  Future<bool> tapAny(WidgetTester tester, List<String> labels, {int index = 0}) async {
    for (final label in labels) {
      final finder = find.text(label).evaluate().isEmpty
          ? find.byTooltip(label)
          : find.text(label);
      if (finder.evaluate().isEmpty) continue;
      final target = finder.evaluate().length > index ? finder.at(index) : finder.first;
      await tester.tap(target, warnIfMissed: false);
      await settle(tester);
      print('TAPPED $label');
      return true;
    }
    print('MISSING any of $labels');
    return false;
  }

  Future<void> enterQuantity(WidgetTester tester, String value) async {
    final field = find.byType(TextField).first;
    await tester.tap(field, warnIfMissed: false);
    await settle(tester, 400);
    await tester.enterText(field, value);
    await settle(tester, 600);
  }

  testWidgets('assignment flows end to end', (WidgetTester tester) async {
    if (Platform.isAndroid) {
      await binding.convertFlutterSurfaceToImage();
      await settle(tester, 600);
    }
    await app.main();
    await settle(tester, 5000);
    mark('01 app booted');
    await shot('01-app-booted');
    await dump(tester, '01-boot');

    // Feature 1: make sure there is a list to work in.
    if (find.text('No watchlists yet').evaluate().isNotEmpty) {
      await tapAny(tester, <String>['New watchlist', 'Create a watchlist']);
      await settle(tester, 900);
      await dump(tester, '02-dialog');
      await tester.enterText(find.byType(TextField).first, 'QA list');
      await settle(tester, 400);
      await tapAny(tester, <String>['Save', 'Create', 'Add']);
      await settle(tester, 1200);
    }
    mark('02 watchlist ready');
    await shot('02-watchlist-ready');
    await dump(tester, '02-ready');

    // Feature 1: the picker lists the ten stocks, then add one.
    await tapAny(tester, <String>['Add stock']);
    await settle(tester, 1200);
    mark('03 picker opened');
    await shot('03-picker-opened');
    await dump(tester, '03-picker');
    // The sheet scrolls, so collect the symbols across a few scrolls.
    const allSymbols = <String>[
      'RELIANCE', 'TCS', 'INFY', 'HDFCBANK', 'ICICIBANK',
      'SBIN', 'ITC', 'LT', 'BHARTIARTL', 'AXISBANK',
    ];
    final seen = <String>{};
    for (var pass = 0; pass < 5; pass++) {
      for (final symbol in allSymbols) {
        if (find.text(symbol).evaluate().isNotEmpty) seen.add(symbol);
      }
      if (seen.length == allSymbols.length) break;
      await tester.drag(find.byType(Scrollable).last, const Offset(0, -240), warnIfMissed: false);
      await settle(tester, 500);
    }
    print('PICKER saw ${seen.length}/10: ${seen.toList()..sort()}');
    expect(seen.length, allSymbols.length, reason: 'picker should list all ten stocks across its scroll');
    // Back to the top of the sheet before picking a stock.
    for (var pass = 0; pass < 5; pass++) {
      await tester.drag(find.byType(Scrollable).last, const Offset(0, 240), warnIfMissed: false);
      await settle(tester, 300);
    }
    await dump(tester, '04-picker-scrolled');
    mark('04 picker lists all ten symbols');
    await shot('04-picker-lists-all-ten-symbols');
    await tapAny(tester, <String>['TCS']);
    await settle(tester, 1500);
    mark('05 stock added');
    await shot('05-stock-added');
    await dump(tester, '05-added');

    // Feature 3: the row opens the ticket pre-filled.
    await tapAny(tester, <String>['TCS']);
    await settle(tester, 2000);
    mark('06 ticket opened');
    await shot('06-ticket-opened');
    await dump(tester, '06-ticket');

    // Feature 3: quantity validation.
    await enterQuantity(tester, '0');
    await dump(tester, '07-qty0');
    expect(find.textContaining('at least 1'), findsWidgets, reason: 'zero quantity blocked');
    // The keyboard squeezes the panel, so bring the last row clear of the action
    // bar before the frame; the list's bottom padding is what makes that possible.
    await tester.drag(find.byType(ListView).last, const Offset(0, -120), warnIfMissed: false);
    await settle(tester, 600);
    mark('07 zero quantity blocked');
    await shot('07-zero-quantity-blocked');

    await enterQuantity(tester, '-5');
    expect(find.textContaining('cannot be negative'), findsWidgets, reason: 'negative blocked');
    await enterQuantity(tester, '2.5');
    expect(find.textContaining('whole number'), findsWidgets, reason: 'fractional blocked');
    mark('08 negative and fractional blocked');
    await shot('08-negative-and-fractional-blocked');

    // Feature 3: a buy through to the confirmation.
    await enterQuantity(tester, '5');
    await dump(tester, '09-qty5');
    await tapAny(tester, <String>['Buy TCS', 'Place order']);
    await settle(tester, 3000);
    mark('09 buy submitted');
    await shot('09-buy-submitted');
    await dump(tester, '09-confirmation');
    expect(find.textContaining('Order placed'), findsWidgets, reason: 'confirmation shown');

    // Feature 4: the holding appears.
    await tapAny(tester, <String>['View holdings']);
    await settle(tester, 2500);
    mark('10 holdings');
    await shot('10-holdings');
    await dump(tester, '10-holdings');
    expect(find.textContaining('Invested'), findsWidgets, reason: 'aggregate card');

    // Feature 4: sell the whole holding, the row disappears.
    await tapAny(tester, <String>['TCS']);
    await settle(tester, 2000);
    await tapAny(tester, <String>['Sell']);
    await settle(tester, 900);
    await enterQuantity(tester, '5');
    await dump(tester, '11-sell-ticket');
    await tapAny(tester, <String>['Sell TCS', 'Place order']);
    await settle(tester, 3000);
    mark('11 sell submitted');
    await shot('11-sell-submitted');
    await dump(tester, '11-sell-confirmation');
    expect(find.textContaining('Order placed'), findsWidgets, reason: 'sell confirmation');
    await tapAny(tester, <String>['View holdings']);
    await settle(tester, 2500);
    await dump(tester, '12-holdings-empty');
    expect(find.textContaining('No holdings yet'), findsWidgets, reason: 'holding removed at zero');
    mark('12 holding removed at zero');
    await shot('12-holding-removed-at-zero');

    // Feature 2: feed controls.
    await tapAny(tester, <String>['Market']);
    await settle(tester, 2000);
    await dump(tester, '13-market');
    mark('13 market');
    await shot('13-market');
    await tapAny(tester, <String>['Stress']);
    await settle(tester, 1500);
    await dump(tester, '14-stress');
    expect(find.textContaining('Normal'), findsWidgets, reason: 'stress engaged');
    mark('14 stress engaged');
    await shot('14-stress-engaged');

    // Feature 3: order history.
    await tapAny(tester, <String>['Orders']);
    await settle(tester, 2000);
    await dump(tester, '15-orders');
    expect(find.textContaining('Buy'), findsWidgets, reason: 'buy in history');
    expect(find.textContaining('Sell'), findsWidgets, reason: 'sell in history');
    mark('15 order history');
    await shot('15-order-history');

    mark('DONE all device flows passed');
    await shot('DONE-all-device-flows-passed');
  });
}
