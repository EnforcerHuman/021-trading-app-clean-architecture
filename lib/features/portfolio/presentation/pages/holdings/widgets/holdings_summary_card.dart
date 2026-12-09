import 'package:flutter/material.dart';

import '../../../../../../core/constants/app_dimens.dart';
import '../../../../../../core/constants/app_strings.dart';
import '../../../../../../core/entities/money.dart';
import '../../../../../../core/theme/app_palette.dart';
import '../../../../../../core/utils/app_responsive.dart';
import '../../../../domain/entities/holdings_summary.dart';

/// Totals across the portfolio, shown above the holdings list.
///
/// The numbers are added up from the same positions the rows draw, so the
/// summary always equals the sum of the rows on screen. The card carries the
/// headline figure the way a broking app shows today's P&L.
class HoldingsSummaryCard extends StatelessWidget {
  /// Creates the card for [summary].
  const HoldingsSummaryCard({required this.summary, super.key});

  /// Totals to show.
  final HoldingsSummary summary;

  @override
  Widget build(BuildContext context) {
    final responsive = AppResponsive.of(context);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final profitLoss = summary.profitLoss;
    final profitLossColor = context.palette.forChange(profitLoss);

    return Padding(
      padding: responsive.padding(
        horizontal: AppDimens.spaceLg,
        vertical: AppDimens.spaceMd,
      ),
      child: Container(
        padding: responsive.all(AppDimens.cardPadding),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(responsive.radius(AppDimens.radiusMd)),
          border: Border.all(color: colorScheme.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              AppStrings.currentValueLabel,
              style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
            ),
            responsive.verticalGap(AppDimens.spaceXxs),
            Text(
              summary.currentValue.format(),
              style: textTheme.headlineSmall?.copyWith(
                fontSize: AppDimens.fontDisplay,
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
                fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
              ),
            ),
            responsive.verticalGap(AppDimens.spaceXs),
            Row(
              children: <Widget>[
                Icon(
                  profitLoss.isNegative
                      ? Icons.arrow_drop_down_rounded
                      : Icons.arrow_drop_up_rounded,
                  size: responsive.square(AppDimens.iconMd),
                  color: profitLossColor,
                ),
                Text(
                  AppStrings.amountWithPercent(
                    profitLoss.format(withSign: true),
                    Money.formatBasisPoints(summary.profitLossBasisPoints),
                  ),
                  style: textTheme.bodyMedium?.copyWith(
                    color: profitLossColor,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            responsive.verticalGap(AppDimens.spaceMd),
            Divider(color: colorScheme.outlineVariant),
            responsive.verticalGap(AppDimens.spaceMd),
            Row(
              children: <Widget>[
                _SummaryCell(
                  label: AppStrings.investedLabel,
                  value: summary.investedValue.format(),
                ),
                _SummaryCell(
                  label: AppStrings.totalPnlLabel,
                  value: profitLoss.format(withSign: true),
                  valueColor: profitLossColor,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// One column of the small footer figures.
class _SummaryCell extends StatelessWidget {
  const _SummaryCell({required this.label, required this.value, this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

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
              style: textTheme.labelMedium?.copyWith(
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
