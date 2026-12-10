import 'package:flutter/material.dart';

import '../../../../../../core/constants/app_dimens.dart';
import '../../../../../../core/constants/app_strings.dart';
import '../../../../../../core/utils/app_responsive.dart';
import '../../../../../market/domain/entities/stock.dart';

/// Shows the stock picker and resolves with the chosen symbol, or null.
///
/// The sheet always lists every stock the app carries, so the picker answers
/// "what can I add" and "what is already in this list" in one place. Stocks in
/// [addedSymbols] are shown ticked and cannot be tapped again.
Future<String?> showStockPickerSheet({
  required BuildContext context,
  required List<Stock> stocks,
  required Set<String> addedSymbols,
}) =>
    showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      // The shell draws its own bottom navigation bar, so the sheet has to be
      // pushed on the root navigator: otherwise the last rows scroll under the
      // bar and the final stock is cut in half.
      useRootNavigator: true,
      builder: (BuildContext sheetContext) =>
          _StockPickerSheet(stocks: stocks, addedSymbols: addedSymbols),
    );

/// Bottom sheet listing every stock, with the ones already in the watchlist
/// marked and disabled.
class _StockPickerSheet extends StatelessWidget {
  const _StockPickerSheet({required this.stocks, required this.addedSymbols});

  final List<Stock> stocks;
  final Set<String> addedSymbols;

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
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: stocks.length,
                itemBuilder: (BuildContext context, int index) {
                  final stock = stocks[index];
                  final isAdded = addedSymbols.contains(stock.symbol);
                  return ListTile(
                    enabled: !isAdded,
                    title: Text(stock.symbol, style: textTheme.labelMedium),
                    subtitle: Text(
                      isAdded ? AppStrings.stockPickerAlreadyAdded : stock.name,
                      style: textTheme.bodySmall,
                    ),
                    trailing: isAdded
                        ? Icon(
                            Icons.check,
                            size: responsive.square(AppDimens.iconSm),
                            color: colorScheme.primary,
                          )
                        : null,
                    onTap: isAdded ? null : () => Navigator.of(context).pop(stock.symbol),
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
