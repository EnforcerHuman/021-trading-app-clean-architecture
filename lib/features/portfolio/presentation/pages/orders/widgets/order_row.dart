
import 'package:flutter/material.dart';

import '../../../../../../core/constants/app_dimens.dart';
import '../../../../../../core/constants/app_strings.dart';
import '../../../../../../core/theme/app_colors.dart';
import '../../../../../../core/utils/app_responsive.dart';
import '../../../../../../core/utils/date_formatting.dart';
import '../../../../domain/entities/trade_order.dart';

/// One filled order.
class OrderRow extends StatelessWidget {
  /// Creates the row for [order].
  const OrderRow({required this.order, super.key});

  /// The order to show.
  final TradeOrder order;

  @override
  Widget build(BuildContext context) {
    final responsive = AppResponsive.of(context);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final isBuy = order.side == OrderSide.buy;
    final sideColor = isBuy ? AppColors.gain : AppColors.loss;

    return Padding(
      padding: responsive.padding(
        horizontal: AppDimens.spaceLg,
        vertical: AppDimens.spaceSm,
      ),
      child: Row(
        children: <Widget>[
          Container(
            padding: responsive.padding(
              horizontal: AppDimens.spaceSm,
              vertical: AppDimens.spaceXxs,
            ),
            decoration: BoxDecoration(
              color: sideColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(responsive.radius(AppDimens.radiusSm)),
            ),
            child: Text(
              isBuy ? AppStrings.buy : AppStrings.sell,
              style: textTheme.bodySmall?.copyWith(color: sideColor, fontWeight: FontWeight.w700),
            ),
          ),
          responsive.horizontalGap(AppDimens.spaceMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(order.symbol, style: textTheme.labelMedium),
                Text(
                  '${order.quantity} @ ${order.price.format()}',
                  style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text(
                order.value.format(),
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
                ),
              ),
              Text(
                DateFormatting.dateTime(order.executedAt),
                style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
