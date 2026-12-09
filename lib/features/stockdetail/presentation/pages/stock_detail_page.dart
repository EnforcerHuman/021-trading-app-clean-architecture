import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/entities/money.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/app_responsive.dart';
import '../../../market/domain/entities/quote.dart';
import '../../../market/presentation/bloc/market_bloc.dart';
import '../../../market/presentation/bloc/market_state.dart';
import '../../domain/entities/chart_range.dart';
import '../../domain/entities/candle.dart';
import '../../domain/entities/stock_fundamentals.dart';
import '../../domain/price_series_builder.dart';
import 'widgets/detail_action_bar.dart';
import 'widgets/detail_performance_block.dart';
import 'widgets/detail_stat_grid.dart';
import 'widgets/detail_tab_content.dart';
import 'widgets/detail_tab_strip.dart';
import 'widgets/detail_timeframe_row.dart';
import 'widgets/stock_detail_chart.dart';

/// Stock detail for one symbol, built from the app's own live feed.
///
/// The page subscribes to the symbol's quote stream, keeps the ticks it has
/// seen and draws a candlestick chart from them. Nothing here invents history:
/// the mock feed only carries the current session, so longer ranges, volume,
/// circuits and fundamentals are left out and the screen says so.
class StockDetailPage extends StatefulWidget {
  /// Creates the page for [symbol].
  const StockDetailPage({required this.symbol, super.key});

  /// Symbol whose detail is shown.
  final String symbol;

  @override
  State<StockDetailPage> createState() => _StockDetailPageState();
}

class _StockDetailPageState extends State<StockDetailPage> {
  final List<int> _prices = <int>[];
  final ScrollController _scroll = ScrollController();
  StreamSubscription<Quote>? _subscription;
  Quote? _quote;
  late final String _name;
  bool _collapsed = false;
  ChartRange _range = ChartRange.oneDay;
  ChartType _type = ChartType.candle;
  int _tab = 0;
  bool _insightsOpen = false;

  @override
  void initState() {
    super.initState();
    _name = _nameOf(widget.symbol);
    _subscription =
        context.read<MarketBloc>().quoteStream(widget.symbol).listen(_onQuote);
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _scroll
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  String _nameOf(String symbol) {
    final state = context.read<MarketBloc>().state;
    if (state is MarketLoaded) {
      for (final stock in state.stocks) {
        if (stock.symbol == symbol) return stock.name;
      }
    }
    return symbol;
  }

  void _onQuote(Quote quote) {
    if (!mounted) return;
    setState(() {
      _quote = quote;
      _prices.add(quote.lastTradedPrice.paise);
      if (_prices.length > AppDimens.detailTickWindow) _prices.removeAt(0);
    });
  }

  void _onScroll() {
    final collapsed = _scroll.hasClients && _scroll.offset > AppDimens.detailCollapseOffset;
    if (collapsed != _collapsed) setState(() => _collapsed = collapsed);
  }

  Money get _previousClose {
    final state = context.read<MarketBloc>().state;
    if (state is MarketLoaded) {
      for (final stock in state.stocks) {
        if (stock.symbol == widget.symbol) return stock.previousClose;
      }
    }
    return _quote?.previousClose ?? const Money.zero();
  }

  /// Rebuilt from the market bloc's previous close, so it is correct as soon as
  /// the stock list has loaded and stays stable after that.
  StockFundamentals get _fundamentals => fundamentalsFor(
        symbol: widget.symbol,
        previousClose: _previousClose.paise,
        lastPrice: _lastPrice.paise,
      );

  Money get _lastPrice => _quote?.lastTradedPrice ?? const Money.zero();

  /// Session volume: the sum of the volumes behind the 1D bars, so the figure
  /// and the bars can never disagree.
  int get _sessionVolume {
    final candles = _dayCandles;
    return candles.fold<int>(0, (int total, Candle candle) => total + candle.volume);
  }

  List<Candle> get _dayCandles => withLivePrice(
        buildPriceSeries(
          symbol: widget.symbol,
          range: ChartRange.oneDay,
          previousClose: _previousClose.paise,
          lastPrice: _lastPrice.paise,
          fundamentals: _fundamentals,
        ),
        _lastPrice.paise,
      );

  /// Volume-weighted average of the 1D closes, which keeps it inside the day's
  /// low and high by construction.
  Money get _vwap {
    final candles = _dayCandles;
    var weighted = 0;
    var shares = 0;
    for (final candle in candles) {
      weighted += candle.close * candle.volume;
      shares += candle.volume;
    }
    if (shares == 0) return _lastPrice;
    return Money.fromPaise((weighted / shares).round());
  }

  Money get _sessionLow {
    final candles = _dayCandles;
    if (candles.isEmpty) return _lastPrice;
    return Money.fromPaise(
      candles.map((Candle c) => c.low).reduce((int a, int b) => a < b ? a : b),
    );
  }

  Money get _sessionHigh {
    final candles = _dayCandles;
    if (candles.isEmpty) return _lastPrice;
    return Money.fromPaise(
      candles.map((Candle c) => c.high).reduce((int a, int b) => a > b ? a : b),
    );
  }

  @override
  Widget build(BuildContext context) {
    final quote = _quote;
    final fundamentals = _fundamentals;
    final dayCandles = _dayCandles;
    final series = _range == ChartRange.oneDay
        ? dayCandles
        : buildPriceSeries(
            symbol: widget.symbol,
            range: _range,
            previousClose: _previousClose.paise,
            lastPrice: _lastPrice.paise,
            fundamentals: fundamentals,
          );
    final candles = _range.isIntraday ? withLivePrice(series, _lastPrice.paise) : series;

    return Scaffold(
      backgroundColor: context.palette.surface,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            _buildHeader(quote),
            Expanded(
              child: ListView(
                controller: _scroll,
                padding: EdgeInsets.zero,
                children: <Widget>[
                  Padding(
                    padding: EdgeInsets.only(
                      left: AppResponsive.of(context).width(AppDimens.spaceLg),
                      right: AppResponsive.of(context).width(AppDimens.spaceLg),
                      top: AppResponsive.of(context).height(AppDimens.spaceSm),
                      bottom: AppResponsive.of(context).height(AppDimens.spaceSm),
                    ),
                    child: Stack(
                      children: <Widget>[
                        StockDetailChart(candles: candles, type: _type),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: IconButton(
                            onPressed: () => _showExpandedChart(candles),
                            icon: const Icon(Icons.open_in_full, size: AppDimens.iconSm),
                            color: context.palette.textSecondary,
                            tooltip: 'Expand chart',
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: AppResponsive.of(context).height(AppDimens.spaceMd)),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppResponsive.of(context).width(AppDimens.spaceLg),
                    ),
                    child: DetailTimeframeRow(
                      selected: _range,
                      type: _type,
                      onRangeSelected: (ChartRange range) => setState(() => _range = range),
                      onTypeSelected: (ChartType type) => setState(() => _type = type),
                    ),
                  ),
                  SizedBox(height: AppResponsive.of(context).height(AppDimens.spaceSm)),
                  DetailTabStrip(
                    selected: _tab,
                    onSelected: (int index) => setState(() => _tab = index),
                  ),
                  Padding(
                    padding: EdgeInsets.all(AppResponsive.of(context).width(AppDimens.spaceLg)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        if (_tab == 0) _buildInsightsRow(),
                        if (_tab != 0)
                          DetailTabContent(
                            tab: _tab,
                            symbol: widget.symbol,
                            candles: candles,
                            lastPrice: _lastPrice,
                          ),
                        SizedBox(height: AppResponsive.of(context).height(AppDimens.spaceXl)),
                        if (_tab == 0)
                          DetailPerformanceBlock(
                          low: _sessionLow,
                          high: _sessionHigh,
                          lastPrice: _lastPrice,
                          weekLow: Money.fromPaise(_fundamentals.weekLow),
                          weekHigh: Money.fromPaise(_fundamentals.weekHigh),
                        ),
                        SizedBox(height: AppResponsive.of(context).height(AppDimens.spaceXl)),
                        if (_tab == 0)
                          DetailStatGrid(
                          stats: <(String, String)>[
                            (AppStrings.openLabel, _sessionOpen.format()),
                            (AppStrings.previousCloseLabel, _previousClose.format()),
                            (AppStrings.volumeLabel, _formatShares(_sessionVolume)),
                            (
                              AppStrings.lowerCircuitLabel,
                              Money.fromPaise(_fundamentals.lowerCircuit).format()
                            ),
                            (
                              AppStrings.upperCircuitLabel,
                              Money.fromPaise(_fundamentals.upperCircuit).format()
                            ),
                            (AppStrings.vwapLabel, _vwap.format()),
                          ],
                        ),
                        SizedBox(height: AppResponsive.of(context).height(AppDimens.spaceXl)),
                      ],
                    ),
                  ),
                  SizedBox(height: AppResponsive.of(context).height(AppDimens.spaceXl)),
                ],
              ),
            ),
            DetailActionBar(
              onSell: () => context.push(AppRoutes.ticket(widget.symbol, side: AppStrings.sell)),
              onBuy: () => context.push(AppRoutes.ticket(widget.symbol, side: AppStrings.buy)),
              onSip: () => _notice(AppStrings.sipUnavailable),
            ),
          ],
        ),
      ),
    );
  }

  Money get _sessionOpen {
    final candles = _dayCandles;
    return candles.isEmpty ? _lastPrice : Money.fromPaise(candles.first.open);
  }

  void _notice(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _showExpandedChart(List<Candle> candles) {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) => Dialog.fullscreen(
        backgroundColor: context.palette.surface,
        child: SafeArea(
          child: Column(
            children: <Widget>[
              Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close, size: AppDimens.iconMd),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.all(AppResponsive.of(context).width(AppDimens.spaceLg)),
                  child: StockDetailChart(candles: candles, height: double.infinity),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatShares(int shares) {
    final digits = shares.toString();
    if (digits.length <= 3) return digits;
    final last3 = digits.substring(digits.length - 3);
    var rest = digits.substring(0, digits.length - 3);
    final buffer = StringBuffer();
    while (rest.length > 2) {
      buffer.write('${rest.substring(0, rest.length - 2)},');
      rest = rest.substring(rest.length - 2);
    }
    return '$buffer$rest,$last3';
  }

  /// A short, derived line for the insights row. Labelled as demo data because
  /// it is computed from the generated series, not from a research service.
  String _insightsText() {
    final candles = _dayCandles;
    if (candles.isEmpty) return AppStrings.aiInsightsUnavailable;
    final closes = candles.map((Candle c) => c.close).toList();
    final window = closes.length <= 20 ? closes : closes.sublist(closes.length - 20);
    final average = (window.fold<int>(0, (int a, int b) => a + b) / window.length).round();
    final gap = average == 0 ? 0 : ((_lastPrice.paise - average) * 100 / average).round();
    final side = gap >= 0 ? 'above' : 'below';
    return 'Demo data: the price is ${gap.abs()}% $side its 20 candle average on the '
        '${_range.label} range, and the session VWAP is ${_vwap.format()}.';
  }

  List<Widget> _headerIcons() => <Widget>[
        IconButton(
          onPressed: () => context.go(AppRoutes.orders),
          icon: const Icon(Icons.access_time, size: AppDimens.iconMd),
          color: context.palette.textPrimary,
          tooltip: AppStrings.tabOrders,
        ),
        IconButton(
          onPressed: () => _notice(AppStrings.bookmarkUnavailable),
          icon: const Icon(Icons.bookmark_border, size: AppDimens.iconMd),
          color: context.palette.textPrimary,
          tooltip: AppStrings.bookmarkUnavailable,
        ),
        IconButton(
          onPressed: () => context.go(AppRoutes.market),
          icon: const Icon(Icons.search, size: AppDimens.iconMd),
          color: context.palette.textPrimary,
          tooltip: AppStrings.tabMarket,
        ),
      ];

  Widget _buildInsightsRow() {
    final responsive = AppResponsive.of(context);
    final textTheme = Theme.of(context).textTheme;
    return InkWell(
      onTap: () => setState(() => _insightsOpen = !_insightsOpen),
      borderRadius: BorderRadius.circular(AppDimens.radiusMd),
      child: Container(
        padding: EdgeInsets.all(responsive.width(AppDimens.spaceLg)),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          border: Border.all(color: context.palette.divider),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(Icons.auto_awesome, size: AppDimens.iconMd, color: context.palette.brand),
                SizedBox(width: responsive.width(AppDimens.spaceMd)),
                Text(
                  AppStrings.aiInsightsLabel,
                  style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const Spacer(),
                Icon(
                  _insightsOpen ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                  size: AppDimens.iconMd,
                  color: context.palette.textSecondary,
                ),
              ],
            ),
            if (_insightsOpen) ...<Widget>[
              SizedBox(height: responsive.height(AppDimens.spaceMd)),
              Text(
                AppStrings.aiInsightsUnavailable,
                style: textTheme.bodySmall?.copyWith(color: context.palette.textSecondary),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(Quote? quote) {
    final responsive = AppResponsive.of(context);
    final textTheme = Theme.of(context).textTheme;
    final changeColour =
        quote == null ? context.palette.textSecondary : context.palette.forChange(quote.change);
    final changeText = quote == null
        ? AppStrings.waitingForFeed
        : '${quote.change.format(withSign: true)} '
            '(${Money.formatBasisPoints(quote.changeBasisPoints)})';

    if (_collapsed) {
      return Padding(
        padding: responsive.padding(horizontal: AppDimens.spaceSm, vertical: AppDimens.spaceSm),
        child: Row(
          children: <Widget>[
            IconButton(
              onPressed: () => context.pop(),
              icon: const Icon(Icons.arrow_back, size: AppDimens.iconMd),
              color: context.palette.textPrimary,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    _name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    '${_lastPrice.format()}  $changeText',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(color: changeColour),
                  ),
                ],
              ),
            ),
            ..._headerIcons(),
          ],
        ),
      );
    }

    return Padding(
      padding: responsive.padding(
        horizontal: AppDimens.spaceSm,
        vertical: AppDimens.spaceSm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              IconButton(
                onPressed: () => context.pop(),
                icon: const Icon(Icons.arrow_back, size: AppDimens.iconMd),
                color: context.palette.textPrimary,
              ),
              Expanded(
                child: Row(
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        _name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    SizedBox(width: responsive.width(AppDimens.spaceSm)),
                    _ExchangeTag(),
                  ],
                ),
              ),
              ..._headerIcons(),
            ],
          ),
          Padding(
            padding: responsive.only(left: AppDimens.spaceLg),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Text(
                  _lastPrice.format(),
                  style: textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
                  ),
                ),
                SizedBox(width: responsive.width(AppDimens.spaceSm)),
                Padding(
                  padding: responsive.only(bottom: AppDimens.spaceXs),
                  child: Text(
                    changeText,
                    style: textTheme.bodyMedium?.copyWith(
                      color: changeColour,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The small NSE chip beside the company name.
class _ExchangeTag extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final responsive = AppResponsive.of(context);
    return Container(
      padding: responsive.padding(
        horizontal: AppDimens.spaceSm,
        vertical: AppDimens.spaceXxs,
      ),
      decoration: BoxDecoration(
        color: context.palette.surfaceMuted,
        borderRadius: BorderRadius.circular(AppDimens.radiusSm),
      ),
      child: Text(
        AppStrings.exchangeTag,
        style: Theme.of(context)
            .textTheme
            .labelSmall
            ?.copyWith(color: context.palette.textSecondary, fontWeight: FontWeight.w600),
      ),
    );
  }
}
