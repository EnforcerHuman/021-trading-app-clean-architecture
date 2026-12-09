import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/constants/app_dimens.dart';
import '../../../../../core/router/app_routes.dart';
import '../../../../../core/widgets/app_divider.dart';
import '../../../../../core/widgets/app_error_view.dart';
import '../../../../../core/widgets/app_loading_view.dart';
import '../../../domain/entities/stock.dart';
import '../../bloc/market_bloc.dart';
import '../../bloc/market_event.dart';
import '../../bloc/market_state.dart';
import 'widgets/market_row.dart';
import 'widgets/tick_rate_control.dart';

/// Live prices for all ten stocks plus the tick rate control.
///
/// The BLoC itself is provided above the router, because the feed and its rate
/// are shared by every screen.
class MarketPage extends StatelessWidget {
  /// Creates the page.
  const MarketPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<MarketBloc, MarketState>(
      listenWhen: (MarketState previous, MarketState current) =>
          _actionError(current) != _actionError(previous),
      listener: (BuildContext context, MarketState state) {
        final error = _actionError(state);
        if (error == null) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
      },
      child: BlocBuilder<MarketBloc, MarketState>(
        builder: (BuildContext context, MarketState state) => switch (state) {
          MarketInitial() || MarketLoading() => const AppLoadingView(),
          MarketFailure(:final String message) => AppErrorView(
              message: message,
              onRetry: () => context.read<MarketBloc>().add(const MarketRetryRequested()),
            ),
          MarketLoaded(:final List<Stock> stocks, :final int tickRate) => _MarketList(
              stocks: stocks,
              tickRate: tickRate,
            ),
        },
      ),
    );
  }

  static String? _actionError(MarketState state) => switch (state) {
        MarketLoaded(:final String? actionError) => actionError,
        _ => null,
      };
}

/// The loaded market: tick rate control on top, one row per stock below.
class _MarketList extends StatelessWidget {
  const _MarketList({required this.stocks, required this.tickRate});

  final List<Stock> stocks;
  final int tickRate;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        TickRateControl(tickRate: tickRate),
        const AppDivider(inset: AppDimens.spaceMd),
        Expanded(
          child: ListView.separated(
            itemCount: stocks.length,
            separatorBuilder: (BuildContext context, int index) => const AppDivider(),
            itemBuilder: (BuildContext context, int index) {
              final stock = stocks[index];
              return MarketRow(
                key: ValueKey<String>('market_${stock.symbol}'),
                stock: stock,
                onTap: () => context.push(AppRoutes.stockDetail(stock.symbol)),
              );
            },
          ),
        ),
      ],
    );
  }
}
