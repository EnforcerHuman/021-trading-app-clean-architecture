import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/constants/app_dimens.dart';
import '../../../../../../core/utils/app_responsive.dart';
import '../../../../domain/entities/quote.dart';
import '../../../../domain/entities/stock.dart';
import '../../../bloc/market_bloc.dart';
import 'price_change_cell.dart';

/// One row of the market list.
///
/// The row subscribes to its own symbol only, so a tick on another stock never
/// rebuilds it.
class MarketRow extends StatelessWidget {
  /// Creates the row for [stock].
  const MarketRow({required this.stock, required this.onTap, super.key});

  /// The stock shown in the row.
  final Stock stock;

  /// Called when the row is tapped; opens the trade ticket for the stock.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final responsive = AppResponsive.of(context);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final stream = context.read<MarketBloc>().quoteStream(stock.symbol);

    return InkWell(
      onTap: onTap,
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
                    Text(stock.symbol, style: textTheme.labelMedium),
                    Text(
                      stock.name,
                      maxLines: AppDimens.maxNameLines,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              StreamBuilder<Quote>(
                stream: stream,
                builder: (context, snapshot) {
                  final quote = snapshot.data;
                  if (quote == null) return const SizedBox.shrink();
                  return PriceChangeCell(quote: quote);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
