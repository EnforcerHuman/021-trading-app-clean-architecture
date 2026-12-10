import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../core/constants/app_dimens.dart';
import '../../../../../../core/constants/app_strings.dart';
import '../../../../../../core/entities/money.dart';
import '../../../../../../core/router/app_routes.dart';
import '../../../../../../core/theme/app_palette.dart';
import '../../../../../../core/utils/app_responsive.dart';
import '../../../../../../core/widgets/app_error_view.dart';
import '../../../../../../core/widgets/app_loading_view.dart';
import '../../../../../../core/widgets/sparkline.dart';
import '../../../../../market/domain/entities/quote.dart';
import '../../../../../market/presentation/bloc/market_bloc.dart';
import '../../../bloc/ticket_bloc.dart';
import '../../../bloc/ticket_event.dart';
import '../../../bloc/ticket_state.dart';
import '../../../../domain/entities/trade_order.dart';
import 'ticket_quantity_field.dart';
import 'ticket_side_selector.dart';

/// Body of the trade ticket, laid out like a broking app's order screen: the
/// stock and its chart on top, the buy/sell switch, then the order panel, with
/// the call to action pinned to the bottom of the screen.
class TicketView extends StatelessWidget {
  /// Creates the view for [symbol].
  const TicketView({required this.symbol, super.key});

  /// Symbol being traded.
  final String symbol;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => context.canPop() ? context.pop() : context.go(AppRoutes.market),
          icon: const Icon(Icons.arrow_back),
          tooltip: AppStrings.backToMarket,
        ),
        titleSpacing: 0,
        title: InkWell(
          onTap: () => context.push(AppRoutes.stockDetail(symbol)),
          borderRadius: BorderRadius.circular(AppDimens.radiusSm),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(symbol),
              AppResponsive.of(context).horizontalGap(AppDimens.spaceSm),
              const _ExchangeTag(),
              AppResponsive.of(context).horizontalGap(AppDimens.spaceXs),
              Icon(
                Icons.candlestick_chart_outlined,
                size: AppResponsive.of(context).square(AppDimens.iconSm),
                color: context.palette.textSecondary,
              ),
            ],
          ),
        ),
      ),
      body: BlocConsumer<TicketBloc, TicketState>(
        listenWhen: (TicketState previous, TicketState current) => current is TicketPlaced,
        listener: (BuildContext context, TicketState state) {
          if (state is! TicketPlaced) return;
          context.pushReplacement(AppRoutes.confirmation(state.order.id));
        },
        builder: (BuildContext context, TicketState state) => switch (state) {
          TicketLoading() || TicketPlaced() => const AppLoadingView(),
          TicketFailure(:final String message) => AppErrorView(message: message),
          TicketReady ready => _TicketBody(ready: ready),
        },
      ),
    );
  }
}

/// The ticket once it has a price and a balance.
class _TicketBody extends StatelessWidget {
  const _TicketBody({required this.ready});

  final TicketReady ready;

  @override
  Widget build(BuildContext context) {
    final responsive = AppResponsive.of(context);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final isBuy = ready.side == OrderSide.buy;
    final actionColor = isBuy ? context.palette.gain : context.palette.loss;
    return Column(
      children: <Widget>[
        Expanded(
          child: ListView(
            // The action bar is a sibling below this list, so the list ends at
            // the bar's top edge. With the keyboard up the panel is taller than
            // the space it gets, and the last row used to come to rest sliced
            // by that edge. The bottom padding gives the row room to clear the
            // bar instead, and the gaps are tight enough that the panel fits
            // with the keyboard up on a phone.
            padding: EdgeInsets.only(
              left: responsive.width(AppDimens.spaceLg),
              right: responsive.width(AppDimens.spaceLg),
              top: responsive.height(AppDimens.spaceSm),
              bottom: responsive.height(AppDimens.spaceMd) +
                  responsive.height(AppDimens.buttonHeight),
            ),
            children: <Widget>[
              _PriceCard(ready: ready),
              responsive.verticalGap(AppDimens.spaceMd),
              TicketSideSelector(side: ready.side),
              responsive.verticalGap(AppDimens.spaceMd),
              _OrderPanel(ready: ready),
              if (ready.submitError != null) ...<Widget>[
                responsive.verticalGap(AppDimens.spaceSm),
                Text(
                  ready.submitError!,
                  style: textTheme.bodySmall?.copyWith(color: context.palette.loss),
                ),
              ],
            ],
          ),
        ),
        Container(
          padding: responsive.padding(
            horizontal: AppDimens.spaceLg,
            vertical: AppDimens.spaceMd,
          ),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            border: Border(top: BorderSide(color: colorScheme.outlineVariant)),
          ),
          child: SizedBox(
            height: responsive.height(AppDimens.buttonHeight),
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: actionColor,
                disabledBackgroundColor: context.palette.surfaceMuted,
                foregroundColor: colorScheme.onPrimary,
                disabledForegroundColor: colorScheme.onSurfaceVariant,
                shape: const StadiumBorder(),
              ),
              onPressed: ready.canSubmit
                  ? () => context.read<TicketBloc>().add(const TicketSubmitted())
                  : null,
              child: Text(
                ready.isSubmitting
                    ? AppStrings.placingOrder
                    : isBuy
                        ? AppStrings.buyFor(ready.symbol)
                        : AppStrings.sellFor(ready.symbol),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Exchange badge shown next to the symbol in the app bar.
class _ExchangeTag extends StatelessWidget {
  const _ExchangeTag();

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
        borderRadius: BorderRadius.circular(responsive.radius(AppDimens.radiusSm)),
      ),
      child: Text(
        AppStrings.exchangeTag,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: context.palette.textSecondary,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}

/// Price, change and the recent ticks, in one card.
///
/// The card follows the symbol's own stream, the same one the ticket bloc
/// listens to, so the price, the change and the line are always the same tick.
class _PriceCard extends StatefulWidget {
  const _PriceCard({required this.ready});

  final TicketReady ready;

  @override
  State<_PriceCard> createState() => _PriceCardState();
}

class _PriceCardState extends State<_PriceCard> {
  final List<int> _prices = <int>[];
  StreamSubscription<Quote>? _subscription;
  Quote? _quote;

  @override
  void initState() {
    super.initState();
    final price = widget.ready.lastTradedPrice;
    if (price != null) _prices.add(price.paise);
    _subscription = context.read<MarketBloc>().quoteStream(widget.ready.symbol).listen(_onQuote);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  void _onQuote(Quote quote) {
    if (!mounted) return;
    setState(() {
      _quote = quote;
      _prices.add(quote.lastTradedPrice.paise);
      if (_prices.length > AppDimens.chartPoints) _prices.removeAt(0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final responsive = AppResponsive.of(context);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final quote = _quote;
    final price = quote?.lastTradedPrice ?? widget.ready.lastTradedPrice;
    final changeColor = quote == null ? context.palette.flat : context.palette.forChange(quote.change);
    return Container(
      padding: responsive.all(AppDimens.cardPadding),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(responsive.radius(AppDimens.radiusMd)),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      AppStrings.lastTradedPriceShort,
                      style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                    ),
                    responsive.verticalGap(AppDimens.spaceXxs),
                    Text(
                      price?.format() ?? AppStrings.emptyValue,
                      style: textTheme.headlineMedium?.copyWith(
                        fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              if (quote != null)
                Container(
                  padding: responsive.padding(
                    horizontal: AppDimens.spaceSm,
                    vertical: AppDimens.spaceXs,
                  ),
                  decoration: BoxDecoration(
                    color: changeColor.withValues(alpha: AppDimens.chartFillOpacity),
                    borderRadius: BorderRadius.circular(responsive.radius(AppDimens.radiusSm)),
                  ),
                  child: Text(
                    '${quote.change.format(withSign: true)}  '
                    '${Money.formatBasisPoints(quote.changeBasisPoints)}',
                    style: textTheme.bodySmall?.copyWith(
                      color: changeColor,
                      fontWeight: FontWeight.w700,
                      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
                    ),
                  ),
                ),
            ],
          ),
          responsive.verticalGap(AppDimens.spaceMd),
          SizedBox(
            height: responsive.height(AppDimens.chartHeight),
            width: double.infinity,
            child: Sparkline(
              prices: List<int>.unmodifiable(_prices),
              color: changeColor,
              filled: true,
              width: responsive.width(AppDimens.designWidth),
              height: AppDimens.chartHeight,
            ),
          ),
        ],
      ),
    );
  }
}

/// The order panel: quantity stepper, order type, and the money rows.
class _OrderPanel extends StatelessWidget {
  const _OrderPanel({required this.ready});

  final TicketReady ready;

  @override
  Widget build(BuildContext context) {
    final responsive = AppResponsive.of(context);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: responsive.all(AppDimens.cardPadding),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(responsive.radius(AppDimens.radiusMd)),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        children: <Widget>[
          TicketQuantityField(
            quantityText: ready.quantityText,
            errorText: ready.quantityError,
          ),
          responsive.verticalGap(AppDimens.spaceMd),
          Divider(height: AppDimens.dividerThickness, color: colorScheme.outlineVariant),
          responsive.verticalGap(AppDimens.spaceSm),
          // Plain text, not a chip: the order type is always market, so this line
          // is a statement of fact and must not look like a control.
          Row(
            children: <Widget>[
              Text(AppStrings.orderTypeLabel, style: textTheme.bodySmall),
              const Spacer(),
              Text(
                AppStrings.marketOrderType,
                style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
              ),
            ],
          ),
          responsive.verticalGap(AppDimens.spaceSm),
          Divider(height: AppDimens.dividerThickness, color: colorScheme.outlineVariant),
          responsive.verticalGap(AppDimens.spaceSm),
          _MoneyRow(label: AppStrings.orderValueLabel, value: ready.orderValue.format()),
          responsive.verticalGap(AppDimens.spaceXs),
          _MoneyRow(
            label: AppStrings.availableMarginLabel,
            value: ready.walletBalance?.format() ?? AppStrings.emptyValue,
          ),
        ],
      ),
    );
  }
}

/// One label and amount line inside the order panel.
class _MoneyRow extends StatelessWidget {
  const _MoneyRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: <Widget>[
        Text(
          label,
          style: textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w700,
            fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
