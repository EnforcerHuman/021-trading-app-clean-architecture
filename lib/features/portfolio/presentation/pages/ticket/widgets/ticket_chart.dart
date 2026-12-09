import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/constants/app_dimens.dart';
import '../../../../../../core/theme/app_colors.dart';
import '../../../../../../core/utils/app_responsive.dart';
import '../../../../../../core/widgets/sparkline.dart';
import '../../../../../market/domain/entities/quote.dart';
import '../../../../../market/presentation/bloc/market_bloc.dart';

/// The price chart under the ticket header.
///
/// It follows the same per-symbol stream the market row uses, so the line and
/// the last traded price always come from the same ticks. It keeps more points
/// than a row does, because it has the room.
class TicketChart extends StatefulWidget {
  /// Creates the chart for [symbol].
  const TicketChart({required this.symbol, super.key});

  /// Symbol whose ticks are charted.
  final String symbol;

  @override
  State<TicketChart> createState() => _TicketChartState();
}

class _TicketChartState extends State<TicketChart> {
  final List<int> _prices = <int>[];
  StreamSubscription<Quote>? _subscription;
  Quote? _quote;

  @override
  void initState() {
    super.initState();
    _subscription =
        context.read<MarketBloc>().quoteStream(widget.symbol).listen(_onQuote);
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
    final quote = _quote;
    return SizedBox(
      height: responsive.height(AppDimens.chartHeight),
      width: double.infinity,
      child: Sparkline(
        prices: List<int>.unmodifiable(_prices),
        color: quote == null ? AppColors.flat : AppColors.forChange(quote.change),
        filled: true,
        width: responsive.width(AppDimens.designWidth),
        height: AppDimens.chartHeight,
      ),
    );
  }
}
