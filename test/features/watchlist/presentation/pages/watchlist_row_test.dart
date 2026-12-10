import 'dart:async';

import 'package:dartz/dartz.dart' show right;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:trading_app/core/constants/app_dimens.dart';
import 'package:trading_app/core/entities/money.dart';
import 'package:trading_app/core/entities/price_direction.dart';
import 'package:trading_app/core/theme/app_theme.dart';
import 'package:trading_app/core/usecases/usecase.dart';
import 'package:trading_app/core/utils/app_responsive.dart';
import 'package:trading_app/core/widgets/sparkline.dart';
import 'package:trading_app/features/market/domain/entities/quote.dart';
import 'package:trading_app/features/market/domain/entities/stock.dart';
import 'package:trading_app/features/market/domain/usecases/get_stocks.dart';
import 'package:trading_app/features/market/domain/usecases/get_tick_rate.dart';
import 'package:trading_app/features/market/domain/usecases/set_tick_rate.dart';
import 'package:trading_app/features/market/domain/usecases/watch_quote.dart';
import 'package:trading_app/features/market/domain/usecases/watch_tick_rate.dart';
import 'package:trading_app/features/market/presentation/bloc/market_bloc.dart';
import 'package:trading_app/features/market/presentation/pages/market/widgets/price_change_cell.dart';
import 'package:trading_app/features/watchlist/presentation/pages/watchlists/widgets/watchlist_row.dart';

class _MockGetStocks extends Mock implements GetStocks {}

class _MockGetTickRate extends Mock implements GetTickRate {}

class _MockWatchTickRate extends Mock implements WatchTickRate {}

class _MockSetTickRate extends Mock implements SetTickRate {}

class _MockWatchQuote extends Mock implements WatchQuote {}

void main() {
  late MarketBloc marketBloc;
  late StreamController<Quote> tcsQuotes;
  late StreamController<Quote> infyQuotes;

  Quote quoteFor(String symbol, int paise) => Quote(
        symbol: symbol,
        lastTradedPrice: Money.fromPaise(paise),
        previousClose: Money.fromPaise(paise - 5000),
        direction: PriceDirection.up,
      );

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const WatchQuoteParams(symbol: 'TCS'));
  });

  setUp(() {
    tcsQuotes = StreamController<Quote>.broadcast();
    infyQuotes = StreamController<Quote>.broadcast();

    final watchQuote = _MockWatchQuote();
    when(() => watchQuote(any())).thenAnswer((Invocation invocation) {
      final params = invocation.positionalArguments.first as WatchQuoteParams;
      return params.symbol == 'TCS' ? tcsQuotes.stream : infyQuotes.stream;
    });

    final getStocks = _MockGetStocks();
    when(() => getStocks(any())).thenAnswer((_) async => right(<Stock>[]));
    final getTickRate = _MockGetTickRate();
    when(() => getTickRate(any())).thenAnswer((_) async => right(10));
    final watchTickRate = _MockWatchTickRate();
    when(() => watchTickRate(any())).thenAnswer((_) => const Stream<int>.empty());
    final setTickRate = _MockSetTickRate();

    marketBloc = MarketBloc(getStocks, getTickRate, watchTickRate, setTickRate, watchQuote);
  });

  tearDown(() async {
    await marketBloc.close();
    await tcsQuotes.close();
    await infyQuotes.close();
  });

  Future<void> pumpRow(
    WidgetTester tester, {
    VoidCallback? onTap,
    String symbol = 'TCS',
    String name = 'Tata Consultancy Services',
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: BlocProvider<MarketBloc>.value(
          value: marketBloc,
          child: Scaffold(
            body: WatchlistRow(
              index: 0,
              symbol: symbol,
              name: name,
              onTap: onTap ?? () {},
              onOpenDetail: () {},
              onRemove: () {},
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('a watchlist row shows the live price of its own symbol', (
    WidgetTester tester,
  ) async {
    await pumpRow(tester);
    tcsQuotes.add(quoteFor('TCS', 410000));
    await tester.pump();
    await tester.pump();

    expect(find.text('₹4,100.00'), findsOneWidget);
    expect(find.text('TCS'), findsOneWidget);
  });

  testWidgets('the row follows a new tick without rebuilding anything else', (
    WidgetTester tester,
  ) async {
    await pumpRow(tester);
    tcsQuotes.add(quoteFor('TCS', 410000));
    await tester.pump();
    await tester.pump();
    tcsQuotes.add(quoteFor('TCS', 415000));
    await tester.pump();
    await tester.pump();

    expect(find.text('₹4,150.00'), findsOneWidget);
    expect(find.text('₹4,100.00'), findsNothing);
  });

  testWidgets('tapping a row calls back so the ticket can open', (WidgetTester tester) async {
    var taps = 0;
    await pumpRow(tester, onTap: () => taps++);

    await tester.tap(find.byType(WatchlistRow));
    await tester.pump();

    expect(taps, 1);
  });

  testWidgets('the sparkline stays inside its own box at phone width', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(402 * 3, 874 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpRow(tester, symbol: 'RELIANCE', name: 'Reliance Industries');
    for (var tick = 0; tick < 8; tick++) {
      infyQuotes.add(quoteFor('RELIANCE', 294575 + tick * 125));
      await tester.pump();
    }
    await tester.pump();

    final spark = tester.getRect(find.byType(Sparkline));
    final price = tester.getRect(find.byType(PriceChangeCell));
    expect(
      price.left - spark.right,
      greaterThanOrEqualTo(8),
      reason: 'the line needs a real gap before the price column',
    );
    expect(
      spark.width,
      moreOrLessEquals(const AppResponsive(screenWidth: 402).width(AppDimens.sparkWidth), epsilon: 0.01),
      reason: 'the sparkline box is fixed, it cannot grow into its neighbours',
    );
    expect(
      find.ancestor(of: find.byType(Sparkline), matching: find.byType(ClipRect)),
      findsOneWidget,
      reason: 'the line is clipped to its own box',
    );

    final symbol = tester.widget<Text>(find.text('RELIANCE'));
    expect(symbol.maxLines, 1);
    expect(symbol.softWrap, isFalse);
  });
}
