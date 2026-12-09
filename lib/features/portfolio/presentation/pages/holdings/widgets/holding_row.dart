
import 'package:flutter/material.dart';

import '../../../../../../core/constants/app_dimens.dart';
import '../../../../../../core/constants/app_strings.dart';
import '../../../../../../core/entities/money.dart';
import '../../../../../../core/theme/app_colors.dart';
import '../../../../../../core/utils/app_responsive.dart';
import '../../../../domain/entities/position.dart';

/// One holding: quantity and average cost, live value, and live P&L.
class HoldingRow extends StatelessWidget {
  /// Creates the row for [position].
  const HoldingRow({required this.position, required this.onTap, super.key});

  /// The position to show.
  final Position position;

  /// Called when the row is tapped; opens the trade ticket for the symbol.
  final VoidCallback onTap;

  static const TextStyle _numericStyle = TextStyle(
    fontSize: AppDimens.fontBody,
    fontWeight: FontWeight.w600,
    fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
  );

  @override
  Widget build(BuildContext context) {
    final responsive = AppResponsive.of(context);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final profitLoss = position.profitLoss;
    final profitLossColor = AppColors.forChange(profitLoss);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: responsive.padding(
          horizontal: AppDimens.spaceLg,
          vertical: AppDimens.spaceSm,
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              flex: 4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(position.symbol, style: textTheme.labelMedium),
                  Text(
                    AppStrings.holdingSubtitle(position.quantity, position.averageCost.format()),
                    style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Text(position.lastTradedPrice.format(), style: _numericStyle),
                  Text(
                    position.currentValue.format(),
                    style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Text(
                    profitLoss.format(withSign: true),
                    style: _numericStyle.copyWith(color: profitLossColor),
                  ),
                  Text(
                    Money.formatBasisPoints(position.profitLossBasisPoints),
                    style: textTheme.bodySmall?.copyWith(color: profitLossColor),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
