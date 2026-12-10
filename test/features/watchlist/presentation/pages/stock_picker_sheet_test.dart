import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/core/constants/app_strings.dart';
import 'package:trading_app/core/entities/money.dart';
import 'package:trading_app/features/market/domain/entities/stock.dart';
import 'package:trading_app/features/watchlist/presentation/pages/watchlists/widgets/stock_picker_sheet.dart';

/// The picker has to answer "what can I add" and "what is already here" in one
/// list, so it always shows every stock the app carries.
void main() {
  List<Stock> stocks() => <Stock>[
        for (final String symbol in <String>[
          'RELIANCE',
          'TCS',
          'INFY',
          'HDFCBANK',
          'ICICIBANK',
          'SBIN',
          'ITC',
          'LT',
          'BHARTIARTL',
          'AXISBANK',
        ])
          Stock(symbol: symbol, name: '$symbol Ltd', previousClose: const Money.fromPaise(100000)),
      ];

  /// A tall surface so all ten tiles are built: a bottom sheet only builds the
  /// tiles that fit its height.
  void useTallScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(600, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<String?> openPicker(WidgetTester tester, Set<String> added) async {
    useTallScreen(tester);
    String? picked;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (BuildContext context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                picked = await showStockPickerSheet(
                  context: context,
                  stocks: stocks(),
                  addedSymbols: added,
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return picked;
  }

  testWidgets('lists all ten stocks even when some are already added', (WidgetTester tester) async {
    await openPicker(tester, <String>{'RELIANCE', 'TCS'});

    expect(find.byType(ListTile), findsNWidgets(10));
    expect(find.text('RELIANCE'), findsOneWidget);
    expect(find.text('AXISBANK'), findsOneWidget);
    expect(find.text(AppStrings.stockPickerAlreadyAdded), findsNWidgets(2));
    expect(find.byIcon(Icons.check), findsNWidgets(2));
  });

  testWidgets('an added stock cannot be picked again', (WidgetTester tester) async {
    await openPicker(tester, <String>{'RELIANCE'});

    await tester.tap(find.text('RELIANCE'));
    await tester.pumpAndSettle();

    // The sheet is still open because the tile is disabled.
    expect(find.text(AppStrings.stockPickerTitle), findsOneWidget);
  });

  testWidgets('a stock that is not in the list is picked and closes the sheet', (
    WidgetTester tester,
  ) async {
    useTallScreen(tester);
    String? picked;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (BuildContext context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                picked = await showStockPickerSheet(
                  context: context,
                  stocks: stocks(),
                  addedSymbols: <String>{'RELIANCE'},
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('INFY'));
    await tester.pumpAndSettle();

    expect(picked, 'INFY');
    expect(find.text(AppStrings.stockPickerTitle), findsNothing);
  });
}
