
import 'package:flutter/material.dart';

import '../../../../../../core/constants/app_dimens.dart';
import '../../../../../../core/constants/app_strings.dart';
import '../../../../../../core/entities/money.dart';
import '../../../../../../core/theme/app_colors.dart';
import '../../../../../../core/utils/app_responsive.dart';
import '../../../../domain/entities/holdings_summary.dart';

/// Totals across the portfolio, shown above the holdings list.
///
/// The numbers are added up from the same positions the rows draw, so the
/// summary always equals the sum of the rows on screen.
class HoldingsSummaryCard extends StatelessWidget {
  /// Creates the card for [summary].
  const HoldingsSummaryCard({required this.summary, super.key});

  /// Totals to show.
  final HoldingsSummary summary;

  @override
  Widget build(BuildContext context) {
    final responsive = AppResponsive.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final profitLoss = summary.profitLoss;

    return Container(
      color: colorScheme.surfaceContainerHighest,
      padding: responsive.padding(
        horizontal: AppDimens.spaceMd,
        vertical: AppDimens.spaceMd,
      ),
      child: Row(
        children: <Widget>[
          _SummaryCell(
            label: AppStrings.investedLabel,
            value: summary.investedValue.format(),
          ),
          _SummaryCell(
            label: AppStrings.currentValueLabel,
            value: summary.currentValue.format(),
          ),
          _SummaryCell(
            label: AppStrings.totalPnlLabel,
            value: AppStrings.amountWithPercent(
              profitLoss.format(withSign: true),
              Money.formatBasisPoints(summary.profitLossBasisPoints),
            ),
            valueColor: AppColors.forChange(profitLoss),
            emphasised: true,
          ),
        ],
      ),
    );
  }
}

/// One column of the summary.
class _SummaryCell extends StatelessWidget {
  const _SummaryCell({
    required this.label,
    required this.value,
    this.valueColor,
    this.emphasised = false,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final bool emphasised;

  @override
  Widget build(BuildContext context) {
    final responsive = AppResponsive.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          responsive.verticalGap(AppDimens.spaceXxs),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: (emphasised ? textTheme.titleMedium : textTheme.bodyMedium)?.copyWith(
                color: valueColor,
                fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
