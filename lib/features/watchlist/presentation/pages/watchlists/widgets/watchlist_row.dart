import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/constants/app_dimens.dart';
import '../../../../../../core/constants/app_strings.dart';
import '../../../../../../core/theme/app_palette.dart';
import '../../../../../../core/utils/app_responsive.dart';
import '../../../../../../core/widgets/sparkline.dart';
import '../../../../../market/domain/entities/quote.dart';
import '../../../../../market/presentation/bloc/market_bloc.dart';
import '../../../../../market/presentation/pages/market/widgets/price_change_cell.dart';

/// One stock inside a watchlist.
///
/// The row binds to its own symbol's quote stream, which is what keeps a row
/// showing the right price after the list is reordered: the subscription
/// belongs to the symbol, not to the position in the list. The last few prices
/// feed the sparkline, so the row reads like a market row.
class WatchlistRow extends StatefulWidget {
  /// Creates the row.
  const WatchlistRow({
    required this.index,
    required this.symbol,
    required this.name,
    required this.onTap,
    required this.onOpenDetail,
    required this.onRemove,
    super.key,
  });

  /// Position in the watchlist, used by the drag handle.
  final int index;

  /// Symbol shown in the row.
  final String symbol;

  /// Company name shown under the symbol.
  final String name;

  /// Called when the row is tapped; opens the pre-filled trade ticket.
  final VoidCallback onTap;

  /// Called when the detail icon is tapped; opens the stock detail screen.
  final VoidCallback onOpenDetail;

  /// Called when the person removes the stock from the list.
  final VoidCallback onRemove;

  @override
  State<WatchlistRow> createState() => _WatchlistRowState();
}

class _WatchlistRowState extends State<WatchlistRow> {
  final List<int> _prices = <int>[];
  StreamSubscription<Quote>? _subscription;
  Quote? _quote;

  @override
  void initState() {
    super.initState();
    _subscription = context.read<MarketBloc>().quoteStream(widget.symbol).listen(_onQuote);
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
      if (_prices.length > AppDimens.sparkPoints) _prices.removeAt(0);
    });
  }

  /// Colour of the sparkline, matching the change shown next to it so the
  /// line and the number never disagree.
  Color get _sparkColor {
    final quote = _quote;
    if (quote != null) return context.palette.forChange(quote.change);
    if (_prices.length < 2) return context.palette.flat;
    return _prices.last >= _prices.first ? context.palette.gain : context.palette.loss;
  }

  @override
  Widget build(BuildContext context) {
    final responsive = AppResponsive.of(context);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final quote = _quote;

    return InkWell(
      onTap: widget.onTap,
      child: SizedBox(
        height: responsive.height(AppDimens.rowHeight),
        child: Padding(
          padding: responsive.padding(horizontal: AppDimens.spaceLg),
          child: Row(
            children: <Widget>[
              Flexible(
                flex: 5,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      widget.symbol,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.labelMedium,
                    ),
                    Text(
                      widget.name,
                      maxLines: AppDimens.maxNameLines,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              if (_prices.length > 1) ...<Widget>[
                SizedBox(width: responsive.width(AppDimens.spaceSm)),
                // A fixed box the line cannot grow out of: the name column
                // takes the slack on this side, the price column keeps its own
                // width, and the clip keeps the line off the change text.
                SizedBox(
                  width: responsive.width(AppDimens.sparkWidth),
                  height: responsive.height(AppDimens.sparkHeight),
                  child: ClipRect(
                    child: Sparkline(
                      prices: List<int>.unmodifiable(_prices),
                      color: _sparkColor,
                    ),
                  ),
                ),
                SizedBox(width: responsive.width(AppDimens.spaceMd)),
              ],
              if (quote != null) PriceChangeCell(quote: quote),
              IconButton(
                onPressed: widget.onOpenDetail,
                tooltip: AppStrings.stockDetailTooltip,
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                icon: Icon(
                  Icons.candlestick_chart_outlined,
                  size: responsive.square(AppDimens.iconSm),
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              ReorderableDragStartListener(
                index: widget.index,
                child: Padding(
                  padding: responsive.padding(horizontal: AppDimens.spaceXs),
                  child: Icon(
                    Icons.drag_indicator_rounded,
                    size: responsive.square(AppDimens.iconMd),
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              IconButton(
                onPressed: widget.onRemove,
                tooltip: AppStrings.delete,
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                icon: Icon(
                  Icons.close_rounded,
                  size: responsive.square(AppDimens.iconSm),
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
