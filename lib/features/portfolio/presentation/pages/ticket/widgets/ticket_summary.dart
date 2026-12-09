import 'package:flutter/material.dart';

import '../../../../../../core/constants/app_dimens.dart';
import '../../../../../../core/constants/app_strings.dart';
import '../../../../../../core/theme/app_colors.dart';
import '../../../../../../core/utils/app_responsive.dart';
import '../../../bloc/ticket_state.dart';

/// Projected order value and the cash available, both live.
class TicketSummary extends StatelessWidget {
  /// Creates the summary for [ready].
  const TicketSummary({required this.ready, super.key});

  /// Ticket state to read from.
  final TicketReady ready;

  @override
  Widget build(BuildContext context) {
    final responsive = AppResponsive.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final balance = ready.walletBalance;
    return Container(
      padding: responsive.all(AppDimens.spaceMd),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(responsive.radius(AppDimens.radiusMd)),
      ),
      child: Column(
        children: <Widget>[
          _SummaryRow(
            label: AppStrings.orderValueLabel,
            value: ready.orderValue.format(),
            emphasised: true,
          ),
          responsive.verticalGap(AppDimens.spaceSm),
          _SummaryRow(
            label: AppStrings.availableBalanceLabel,
            value: balance?.format() ?? AppStrings.emptyValue,
          ),
        ],
      ),
    );
  }
}

/// One label and value line.
class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value, this.emphasised = false});

  final String label;
  final String value;
  final bool emphasised;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Text(
          label,
          style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
        ),
        Text(
          value,
          style: (emphasised ? textTheme.titleMedium : textTheme.labelMedium)?.copyWith(
            color: emphasised ? AppColors.textPrimary : colorScheme.onSurfaceVariant,
            fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
