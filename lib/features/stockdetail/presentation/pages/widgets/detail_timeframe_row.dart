import 'package:flutter/material.dart';

import '../../../../../core/constants/app_dimens.dart';
import '../../../../../core/constants/app_strings.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/utils/app_responsive.dart';

/// The 1D..All range chips under the chart.
///
/// Only 1D is live: the mock feed only carries the current session's ticks, so
/// the other ranges are shown but cannot be selected. They stay visible so the
/// screen keeps its shape, and greyed so nobody mistakes them for working.
class DetailTimeframeRow extends StatelessWidget {
  /// Creates the row.
  const DetailTimeframeRow({required this.selected, super.key});

  /// Index of the selected range in [AppStrings.timeframes].
  final int selected;

  @override
  Widget build(BuildContext context) {
    final responsive = AppResponsive.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: <Widget>[
        for (var index = 0; index < AppStrings.timeframes.length; index++)
          Padding(
            padding: EdgeInsets.only(right: responsive.width(AppDimens.spaceXs)),
            child: _RangeChip(
              label: AppStrings.timeframes[index],
              selected: index == selected,
              enabled: index == 0,
              textTheme: textTheme,
            ),
          ),
        const Spacer(),
        const Icon(Icons.show_chart, size: AppDimens.iconSm, color: AppColors.brand),
      ],
    );
  }
}

class _RangeChip extends StatelessWidget {
  const _RangeChip({
    required this.label,
    required this.selected,
    required this.enabled,
    required this.textTheme,
  });

  final String label;
  final bool selected;
  final bool enabled;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    final responsive = AppResponsive.of(context);
    final colour = selected
        ? AppColors.textPrimary
        : enabled
            ? AppColors.textSecondary
            : AppColors.textSecondary.withValues(alpha: 0.4);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: responsive.width(AppDimens.spaceSm),
        vertical: responsive.width(AppDimens.spaceXxs),
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppDimens.radiusPill),
        border: selected ? Border.all(color: AppColors.textPrimary) : null,
      ),
      child: Text(
        label,
        style: textTheme.labelSmall?.copyWith(
          color: colour,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
    );
  }
}
