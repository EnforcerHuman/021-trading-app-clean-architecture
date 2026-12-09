import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/entities/money.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_responsive.dart';
import '../../../market/domain/entities/quote.dart';
import '../../../market/presentation/bloc/market_bloc.dart';
import '../../../market/presentation/bloc/market_state.dart';
import '../../domain/candle_builder.dart';
import 'widgets/detail_action_bar.dart';
import 'widgets/detail_performance_block.dart';
import 'widgets/detail_stat_grid.dart';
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

  Money get _lastPrice => _quote?.lastTradedPrice ?? const Money.zero();

  Money get _sessionLow {
    if (_prices.isEmpty) return _lastPrice;
    return Money.fromPaise(_prices.reduce((int a, int b) => a < b ? a : b));
  }

  Money get _sessionHigh {
    if (_prices.isEmpty) return _lastPrice;
    return Money.fromPaise(_prices.reduce((int a, int b) => a > b ? a : b));
  }

  @override
  Widget build(BuildContext context) {
    final quote = _quote;
    final candles = buildCandles(
      _prices,
      ticksPerCandle: ticksPerCandleFor(_prices.length),
    );

    return Scaffold(
      backgroundColor: AppColors.surface,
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
                    child: StockDetailChart(candles: candles),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppResponsive.of(context).width(AppDimens.spaceLg),
                    ),
                    child: Text(
                      AppStrings.volumeUnavailable,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: AppColors.textSecondary),
                    ),
                  ),
                  SizedBox(height: AppResponsive.of(context).height(AppDimens.spaceMd)),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppResponsive.of(context).width(AppDimens.spaceLg),
                    ),
                    child: const DetailTimeframeRow(selected: 0),
                  ),
                  SizedBox(height: AppResponsive.of(context).height(AppDimens.spaceSm)),
                  const DetailTabStrip(),
                  Padding(
                    padding: EdgeInsets.all(AppResponsive.of(context).width(AppDimens.spaceLg)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        _buildInsightsRow(),
                        SizedBox(height: AppResponsive.of(context).height(AppDimens.spaceXl)),
                        DetailPerformanceBlock(
                          low: _sessionLow,
                          high: _sessionHigh,
                          lastPrice: _lastPrice,
                        ),
                        SizedBox(height: AppResponsive.of(context).height(AppDimens.spaceXl)),
                        DetailStatGrid(
                          stats: <(String, String)>[
                            (AppStrings.openLabel, _sessionOpen.format()),
                            (AppStrings.previousCloseLabel, quote?.previousClose.format() ?? '—'),
                            (AppStrings.dayChangeLabel, quote?.change.format(withSign: true) ?? '—'),
                          ],
                        ),
                        Text(
                          AppStrings.detailStatsUnavailable,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: AppColors.textSecondary),
                        ),
                        SizedBox(height: AppResponsive.of(context).height(AppDimens.spaceXl)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            DetailActionBar(
              onSell: () => context.push(AppRoutes.ticket(widget.symbol, side: AppStrings.sell)),
              onBuy: () => context.push(AppRoutes.ticket(widget.symbol, side: AppStrings.buy)),
            ),
          ],
        ),
      ),
    );
  }

  Money get _sessionOpen =>
      _prices.isEmpty ? _lastPrice : Money.fromPaise(_prices.first);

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
          border: Border.all(color: AppColors.divider),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                const Icon(Icons.auto_awesome, size: AppDimens.iconMd, color: AppColors.brand),
                SizedBox(width: responsive.width(AppDimens.spaceMd)),
                Text(
                  AppStrings.aiInsightsLabel,
                  style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const Spacer(),
                Icon(
                  _insightsOpen ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                  size: AppDimens.iconMd,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
            if (_insightsOpen) ...<Widget>[
              SizedBox(height: responsive.height(AppDimens.spaceMd)),
              Text(
                AppStrings.aiInsightsUnavailable,
                style: textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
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
        quote == null ? AppColors.textSecondary : AppColors.forChange(quote.change);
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
              color: AppColors.textPrimary,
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
                color: AppColors.textPrimary,
              ),
              Expanded(
                child: Text(
                  _name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              _ExchangeTag(),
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
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppDimens.radiusSm),
      ),
      child: Text(
        AppStrings.exchangeTag,
        style: Theme.of(context)
            .textTheme
            .labelSmall
            ?.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.w600),
      ),
    );
  }
}
