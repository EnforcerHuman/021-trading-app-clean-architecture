import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../core/constants/app_strings.dart';
import '../../../../../../core/router/app_routes.dart';
import '../../../../../../core/widgets/app_divider.dart';
import '../../../../../../core/widgets/app_empty_state.dart';
import '../../../../../../core/widgets/app_error_view.dart';
import '../../../../../../core/widgets/app_loading_view.dart';
import '../../../../domain/entities/holdings_summary.dart';
import '../../../../domain/entities/position.dart';
import '../../../bloc/holdings_bloc.dart';
import '../../../bloc/holdings_event.dart';
import '../../../bloc/holdings_state.dart';
import 'holding_row.dart';
import 'holdings_sort_bar.dart';
import 'holdings_summary_card.dart';

/// Body of the holdings tab: totals, sort control and one row per position.
class HoldingsView extends StatelessWidget {
  /// Creates the view.
  const HoldingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HoldingsBloc, HoldingsState>(
      builder: (BuildContext context, HoldingsState state) => switch (state) {
        HoldingsInitial() || HoldingsLoading() => const AppLoadingView(),
        HoldingsFailure(:final String message) => AppErrorView(
            message: message,
            onRetry: () => context.read<HoldingsBloc>().add(const HoldingsRetryRequested()),
          ),
        HoldingsLoaded(
          :final List<Position> positions,
          :final HoldingsSummary summary,
          :final HoldingSort sort,
        ) =>

          positions.isEmpty
              ? const AppEmptyState(
                  icon: Icons.pie_chart_outline,
                  title: AppStrings.emptyHoldingsTitle,
                  body: AppStrings.emptyHoldingsBody,
                )
              : Column(
                  children: <Widget>[
                    HoldingsSummaryCard(summary: summary),
                    HoldingsSortBar(sort: sort),
                    const AppDivider(),
                    Expanded(
                      child: ListView.separated(
                        itemCount: positions.length,
                        separatorBuilder: (BuildContext context, int index) => const AppDivider(),
                        itemBuilder: (BuildContext context, int index) {
                          final position = positions[index];
                          return HoldingRow(
                            key: ValueKey<String>('holding_${position.symbol}'),
                            position: position,
                            onTap: () => context.push(AppRoutes.ticket(position.symbol)),
                          );
                        },
                      ),
                    ),
                  ],
                ),
      },
    );
  }
}
