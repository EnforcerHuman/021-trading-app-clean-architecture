import 'package:flutter/material.dart';

import '../../../../../../core/constants/app_dimens.dart';
import '../../../../../../core/constants/app_strings.dart';
import '../../../../../../core/entities/money.dart';
import '../../../../../../core/theme/app_palette.dart';
import '../../../../../../core/utils/app_responsive.dart';
import '../../../../domain/entities/position.dart';

/// One holding: how much is held and what it cost on the left, live value and
/// live P&L on the right.
class HoldingRow extends StatelessWidget {
  /// Creates the row for [position].
  const HoldingRow({required this.position, required this.onTap, super.key});

  /// The position to show.
  final Position position;

  /// Called when the row is tapped; opens the trade ticket for the symbol.
  final VoidCallback onTap;

  static TextStyle _numericStyle(AppPalette palette) => TextStyle(
        fontSize: AppDimens.fontNumeric,
        fontWeight: FontWeight.w700,
        color: palette.textPrimary,
        fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
      );

  @override
  Widget build(BuildContext context) {
    final responsive = AppResponsive.of(context);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final profitLoss = position.profitLoss;
    final profitLossColor = context.palette.forChange(profitLoss);

    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: responsive.height(AppDimens.rowHeight),
        child: Padding(
          padding: responsive.padding(horizontal: AppDimens.spaceLg),
          child: Row(
            children: <Widget>[
              Expanded(
                flex: 5,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(position.symbol, style: textTheme.labelMedium),
                    Text(
                      AppStrings.holdingSubtitle(
                        position.quantity,
                        position.averageCost.format(),
                      ),
                      maxLines: AppDimens.maxNameLines,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 4,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Text(position.currentValue.format(), style: _numericStyle(context.palette)),
                    Text(
                      position.lastTradedPrice.format(),
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 4,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Text(
                      profitLoss.format(withSign: true),
                      style: _numericStyle(context.palette).copyWith(color: profitLossColor),
                    ),
                    Text(
                      Money.formatBasisPoints(position.profitLossBasisPoints),
                      style: textTheme.bodySmall?.copyWith(
                        color: profitLossColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
