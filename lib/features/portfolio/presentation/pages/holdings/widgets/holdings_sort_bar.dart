import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/constants/app_dimens.dart';
import '../../../../../../core/constants/app_strings.dart';
import '../../../../../../core/utils/app_responsive.dart';
import '../../../bloc/holdings_bloc.dart';
import '../../../bloc/holdings_event.dart';

/// Chips that choose how the holdings list is ordered.
class HoldingsSortBar extends StatelessWidget {
  /// Creates the bar for the current [sort].
  const HoldingsSortBar({required this.sort, super.key});

  /// Order currently applied.
  final HoldingSort sort;

  @override
  Widget build(BuildContext context) {
    final responsive = AppResponsive.of(context);
    return Padding(
      padding: responsive.padding(
        horizontal: AppDimens.spaceMd,
        vertical: AppDimens.spaceXs,
      ),
      child: Row(
        children: <Widget>[
          Text(AppStrings.sortLabel, style: Theme.of(context).textTheme.bodySmall),
          responsive.horizontalGap(AppDimens.spaceSm),
          Expanded(
            child: Wrap(
              spacing: responsive.width(AppDimens.spaceSm),
              children: <Widget>[
                for (final option in HoldingSort.values)
                  ChoiceChip(
                    label: Text(_labelOf(option)),
                    selected: sort == option,
                    onSelected: (bool selected) {
                      if (!selected) return;
                      context.read<HoldingsBloc>().add(HoldingsSortChanged(option));
                    },
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _labelOf(HoldingSort sort) => switch (sort) {
        HoldingSort.profitLoss => AppStrings.sortByPnl,
        HoldingSort.symbol => AppStrings.sortBySymbol,
        HoldingSort.currentValue => AppStrings.sortByValue,
      };
}
