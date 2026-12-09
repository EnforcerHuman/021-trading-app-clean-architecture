import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/constants/app_dimens.dart';
import '../../../../../../core/constants/app_strings.dart';
import '../../../../../../core/utils/app_responsive.dart';
import '../../../../../market/domain/entities/quote.dart';
import '../../../../../market/presentation/bloc/market_bloc.dart';
import '../../../../../market/presentation/pages/market/widgets/price_change_cell.dart';

/// One stock inside a watchlist.
///
/// The row binds to its own symbol's quote stream, which is what keeps a row
/// showing the right price after the list is reordered: the subscription
/// belongs to the symbol, not to the position in the list.
class WatchlistRow extends StatelessWidget {
  /// Creates the row.
  const WatchlistRow({
    required this.index,
    required this.symbol,
    required this.name,
    required this.onTap,
    required this.onRemove,
    super.key,
  });

  /// Position in the watchlist, used by the drag handle.
  final int index;

  /// Symbol shown in the row.
  final String symbol;

  /// Company name shown under the symbol.
  final String name;

  /// Called when the row is tapped; opens the trade ticket for the stock.
  final VoidCallback onTap;

  /// Called when the person removes the stock from the list.
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final responsive = AppResponsive.of(context);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final stream = context.read<MarketBloc>().quoteStream(symbol);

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
                    Text(symbol, style: textTheme.labelMedium),
                    Text(
                      name,
                      maxLines: AppDimens.maxNameLines,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              StreamBuilder<Quote>(
                stream: stream,
                builder: (BuildContext context, AsyncSnapshot<Quote> snapshot) {
                  final quote = snapshot.data;
                  if (quote == null) return const SizedBox.shrink();
                  return PriceChangeCell(quote: quote);
                },
              ),
              ReorderableDragStartListener(
                index: index,
                child: Padding(
                  padding: responsive.padding(horizontal: AppDimens.spaceXs),
                  child: Icon(
                    Icons.drag_handle,
                    size: responsive.square(AppDimens.iconMd),
                    color: colorScheme.outline,
                  ),
                ),
              ),
              IconButton(
                onPressed: onRemove,
                tooltip: AppStrings.delete,
                icon: Icon(
                  Icons.close,
                  size: responsive.square(AppDimens.iconSm),
                  color: colorScheme.outline,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
