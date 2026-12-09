import 'package:flutter/material.dart';

import '../../../../../../core/constants/app_dimens.dart';
import '../../../../../../core/constants/app_strings.dart';
import '../../../../../../core/utils/app_responsive.dart';
import '../../../../../market/domain/entities/stock.dart';

/// Shows the stock picker and resolves with the chosen symbol, or null.
Future<String?> showStockPickerSheet({
  required BuildContext context,
  required List<Stock> stocks,
}) =>
    showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext sheetContext) => _StockPickerSheet(stocks: stocks),
    );

/// Bottom sheet listing the stocks that can still be added to a watchlist.
class _StockPickerSheet extends StatelessWidget {
  const _StockPickerSheet({required this.stocks});

  final List<Stock> stocks;

  @override
  Widget build(BuildContext context) {
    final responsive = AppResponsive.of(context);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * AppDimens.pickerHeightFactor,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Padding(
              padding: responsive.padding(vertical: AppDimens.spaceSm),
              child: Text(AppStrings.stockPickerTitle, style: textTheme.titleMedium),
            ),
            if (stocks.isEmpty)
              Padding(
                padding: responsive.all(AppDimens.spaceLg),
                child: Text(
                  AppStrings.emptyWatchlistBody,
                  style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                ),
              )
            else
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: stocks.length,
                  itemBuilder: (BuildContext context, int index) {
                    final stock = stocks[index];
                    return ListTile(
                      title: Text(stock.symbol, style: textTheme.labelMedium),
                      subtitle: Text(stock.name, style: textTheme.bodySmall),
                      onTap: () => Navigator.of(context).pop(stock.symbol),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
