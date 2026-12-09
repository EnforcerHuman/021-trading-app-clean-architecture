import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/constants/app_strings.dart';
import '../../../../../../core/widgets/app_divider.dart';
import '../../../../../../core/widgets/app_empty_state.dart';
import '../../../../../../core/widgets/app_error_view.dart';
import '../../../../../../core/widgets/app_loading_view.dart';
import '../../../../domain/entities/trade_order.dart';
import '../../../bloc/orders_bloc.dart';
import '../../../bloc/orders_event.dart';
import '../../../bloc/orders_state.dart';
import 'order_row.dart';

/// Body of the orders tab: the filled orders, newest first.
class OrdersView extends StatelessWidget {
  /// Creates the view.
  const OrdersView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OrdersBloc, OrdersState>(
      builder: (BuildContext context, OrdersState state) => switch (state) {
        OrdersInitial() || OrdersLoading() => const AppLoadingView(),
        OrdersFailure(:final String message) => AppErrorView(
            message: message,
            onRetry: () => context.read<OrdersBloc>().add(const OrdersRetryRequested()),
          ),
        OrdersLoaded(:final List<TradeOrder> orders) => orders.isEmpty
            ? const AppEmptyState(
                icon: Icons.receipt_long,
                title: AppStrings.emptyOrdersTitle,
                body: AppStrings.emptyOrdersBody,
              )
            : ListView.separated(
                itemCount: orders.length,
                separatorBuilder: (BuildContext context, int index) => const AppDivider(),
                itemBuilder: (BuildContext context, int index) => OrderRow(
                  key: ValueKey<String>('order_${orders[index].id}'),
                  order: orders[index],
                ),
              ),
      },
    );
  }
}
