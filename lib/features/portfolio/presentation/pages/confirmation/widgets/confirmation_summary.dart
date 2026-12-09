import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../core/constants/app_dimens.dart';
import '../../../../../../core/constants/app_strings.dart';
import '../../../../../../core/router/app_routes.dart';
import '../../../../../../core/theme/app_palette.dart';
import '../../../../../../core/utils/app_responsive.dart';
import '../../../../../../core/utils/date_formatting.dart';
import '../../../../domain/entities/trade_order.dart';

/// What was bought or sold, with the two ways out of the screen.
class ConfirmationSummary extends StatelessWidget {
  /// Creates the summary for [order].
  const ConfirmationSummary({required this.order, super.key});

  /// The filled order.
  final TradeOrder order;

  @override
  Widget build(BuildContext context) {
    final responsive = AppResponsive.of(context);
    final textTheme = Theme.of(context).textTheme;
    final isBuy = order.side == OrderSide.buy;
    final sideLabel = isBuy ? AppStrings.buy : AppStrings.sell;

    return ListView(
      padding: responsive.all(AppDimens.spaceLg),
      children: <Widget>[
        Center(
          child: Container(
            padding: responsive.all(AppDimens.spaceMd),
            decoration: BoxDecoration(color: context.palette.gainTint, shape: BoxShape.circle),
            child: Icon(
              Icons.check_rounded,
              size: responsive.square(AppDimens.iconMd * 1.8),
              color: context.palette.gain,
            ),
          ),
        ),
        responsive.verticalGap(AppDimens.spaceMd),
        Text(
          AppStrings.confirmationHeadline(sideLabel, order.quantity, order.symbol),
          style: textTheme.titleLarge,
          textAlign: TextAlign.center,
        ),
        responsive.verticalGap(AppDimens.spaceLg),
        Container(
          padding: responsive.all(AppDimens.cardPadding),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(responsive.radius(AppDimens.radiusMd)),
            border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
          ),
          child: Column(
            children: <Widget>[
        _DetailRow(label: AppStrings.priceLabel, value: order.price.format()),
        _DetailRow(label: AppStrings.orderValueLabel, value: order.value.format()),
        _DetailRow(label: AppStrings.sideLabel, value: sideLabel),
        _DetailRow(label: AppStrings.quantityLabel, value: '${order.quantity}'),
        _DetailRow(
          label: AppStrings.executedAtLabel,
          value: DateFormatting.dateTime(order.executedAt),
        ),
        _DetailRow(label: AppStrings.orderIdLabel, value: order.id),
            ],
          ),
        ),
        responsive.verticalGap(AppDimens.spaceXl),
        SizedBox(
          height: responsive.height(AppDimens.buttonHeight),
          child: FilledButton(
            onPressed: () => context.go(AppRoutes.holdings),
            child: const Text(AppStrings.viewHoldings),
          ),
        ),
        responsive.verticalGap(AppDimens.spaceSm),
        TextButton(
          onPressed: () => context.go(AppRoutes.market),
          child: const Text(AppStrings.backToMarket),
        ),
      ],
    );
  }
}

/// One label and value line.
class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppDimens.spaceXs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(
            label,
            style: textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: textTheme.bodyMedium?.copyWith(
                fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
