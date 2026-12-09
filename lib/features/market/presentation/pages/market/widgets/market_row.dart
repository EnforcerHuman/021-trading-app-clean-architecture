import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/constants/app_dimens.dart';
import '../../../../../../core/theme/app_palette.dart';
import '../../../../../../core/utils/app_responsive.dart';
import '../../../../../../core/widgets/sparkline.dart';
import '../../../../domain/entities/quote.dart';
import '../../../../domain/entities/stock.dart';
import '../../../bloc/market_bloc.dart';
import 'price_change_cell.dart';

/// One row of the market list.
///
/// The row subscribes to its own symbol only, so a tick on another stock never
/// rebuilds it, and it keeps the last few prices for the sparkline beside the
/// name.
class MarketRow extends StatefulWidget {
  /// Creates the row for [stock].
  const MarketRow({required this.stock, required this.onTap, super.key});

  /// The stock shown in the row.
  final Stock stock;

  /// Called when the row is tapped; opens the trade ticket for the stock.
  final VoidCallback onTap;

  @override
  State<MarketRow> createState() => _MarketRowState();
}

class _MarketRowState extends State<MarketRow> {
  final List<int> _prices = <int>[];
  StreamSubscription<Quote>? _subscription;
  Quote? _quote;

  @override
  void initState() {
    super.initState();
    _subscription =
        context.read<MarketBloc>().quoteStream(widget.stock.symbol).listen(_onQuote);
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
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(widget.stock.symbol, style: textTheme.labelMedium),
                    Text(
                      widget.stock.name,
                      maxLines: AppDimens.maxNameLines,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              if (_prices.length > 1)
                Padding(
                  padding: responsive.padding(horizontal: AppDimens.spaceMd),
                  child: Sparkline(prices: List<int>.unmodifiable(_prices), color: _sparkColor),
                ),
              if (quote != null) PriceChangeCell(quote: quote),
            ],
          ),
        ),
      ),
    );
  }
}
