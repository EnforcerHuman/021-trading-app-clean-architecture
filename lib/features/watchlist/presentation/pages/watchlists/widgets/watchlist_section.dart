import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../core/constants/app_dimens.dart';
import '../../../../../../core/constants/app_strings.dart';
import '../../../../../../core/router/app_routes.dart';
import '../../../../../../core/utils/app_responsive.dart';
import '../../../../../market/domain/entities/stock.dart';
import '../../../../domain/entities/watchlist.dart';
import '../../../bloc/watchlist_bloc.dart';
import '../../../bloc/watchlist_event.dart';
import '../../../bloc/watchlist_state.dart';
import 'stock_picker_sheet.dart';
import 'watchlist_name_dialog.dart';
import 'watchlist_row.dart';

/// One watchlist: its header, its reorderable rows and its empty state.
class WatchlistSection extends StatelessWidget {
  /// Creates the section for [watchlist].
  const WatchlistSection({required this.watchlist, super.key});

  /// The watchlist being shown.
  final Watchlist watchlist;

  @override
  Widget build(BuildContext context) {
    final responsive = AppResponsive.of(context);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final stocks = _stocksOf(context);

    return Container(
      margin: responsive.padding(
        horizontal: AppDimens.spaceMd,
        vertical: AppDimens.spaceSm,
      ),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(responsive.radius(AppDimens.radiusMd)),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
        Padding(
          padding: responsive.padding(
            horizontal: AppDimens.spaceMd,
            vertical: AppDimens.spaceSm,
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(watchlist.name, style: textTheme.titleMedium),
                    Text(
                      AppStrings.stockCount(watchlist.symbols.length),
                      style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => _addStock(context, stocks),
                icon: const Icon(Icons.add),
                tooltip: AppStrings.addStock,
              ),
              PopupMenuButton<_WatchlistMenuAction>(
                onSelected: (_WatchlistMenuAction action) => switch (action) {
                  _WatchlistMenuAction.rename => _rename(context),
                  _WatchlistMenuAction.delete => _delete(context),
                },
                itemBuilder: (BuildContext context) => const <PopupMenuEntry<_WatchlistMenuAction>>[
                  PopupMenuItem<_WatchlistMenuAction>(
                    value: _WatchlistMenuAction.rename,
                    child: Text(AppStrings.renameWatchlist),
                  ),
                  PopupMenuItem<_WatchlistMenuAction>(
                    value: _WatchlistMenuAction.delete,
                    child: Text(AppStrings.deleteWatchlist),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (watchlist.symbols.isEmpty)
          Padding(
            padding: responsive.padding(
              horizontal: AppDimens.spaceLg,
              vertical: AppDimens.spaceMd,
            ),
            child: Text(
              AppStrings.emptyWatchlistBody,
              style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
            ),
          )
        else
          ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: false,
            itemCount: watchlist.symbols.length,
            onReorder: (int oldIndex, int newIndex) => context.read<WatchlistBloc>().add(
                  WatchlistStockReordered(
                    watchlistId: watchlist.id,
                    oldIndex: oldIndex,
                    newIndex: newIndex,
                  ),
                ),
            itemBuilder: (BuildContext context, int index) {
              final symbol = watchlist.symbols[index];
              return WatchlistRow(
                key: ValueKey<String>('${watchlist.id}_$symbol'),
                index: index,
                symbol: symbol,
                name: _nameFor(symbol, stocks),
                onTap: () => context.push(AppRoutes.ticket(symbol)),
                onOpenDetail: () => context.push(AppRoutes.stockDetail(symbol)),
                onRemove: () => context.read<WatchlistBloc>().add(
                      WatchlistStockRemoved(watchlistId: watchlist.id, symbol: symbol),
                    ),
              );
            },
          ),
        ],
      ),
    );
  }

  /// The stock universe, read from the loaded state rather than fetched again.
  List<Stock> _stocksOf(BuildContext context) {
    final state = context.read<WatchlistBloc>().state;
    return state is WatchlistLoaded ? state.stocks : const <Stock>[];
  }

  String _nameFor(String symbol, List<Stock> stocks) {
    for (final stock in stocks) {
      if (stock.symbol == symbol) return stock.name;
    }
    return symbol;
  }

  Future<void> _addStock(BuildContext context, List<Stock> stocks) async {
    final available =
        stocks.where((Stock stock) => !watchlist.contains(stock.symbol)).toList(growable: false);
    final symbol = await showStockPickerSheet(context: context, stocks: available);
    if (symbol == null || !context.mounted) return;
    context
        .read<WatchlistBloc>()
        .add(WatchlistStockAdded(watchlistId: watchlist.id, symbol: symbol));
  }

  Future<void> _rename(BuildContext context) async {
    final name = await showWatchlistNameDialog(
      context: context,
      title: AppStrings.renameWatchlist,
      initialValue: watchlist.name,
      confirmLabel: AppStrings.save,
    );
    if (name == null || !context.mounted) return;
    context
        .read<WatchlistBloc>()
        .add(WatchlistRenamed(watchlistId: watchlist.id, name: name));
  }

  Future<void> _delete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text(AppStrings.deleteWatchlistQuestion(watchlist.name)),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text(AppStrings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(AppStrings.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    context.read<WatchlistBloc>().add(WatchlistDeleted(watchlist.id));
  }
}

/// Actions offered by a watchlist's overflow menu.
enum _WatchlistMenuAction { rename, delete }
