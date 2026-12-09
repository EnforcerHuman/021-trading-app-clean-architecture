import 'package:flutter/material.dart';

import '../../../../../core/constants/app_dimens.dart';
import '../../../../../core/theme/app_palette.dart';
import '../../../../../core/utils/app_responsive.dart';
import '../../../domain/entities/chart_range.dart';

/// The range chips and the chart type button under the chart.
///
/// Every range is selectable; the type button at the right end switches between
/// line, candles and bars and shows which one is active.
class DetailTimeframeRow extends StatelessWidget {
  /// Creates the row.
  const DetailTimeframeRow({
    required this.selected,
    required this.type,
    required this.onRangeSelected,
    required this.onTypeSelected,
    super.key,
  });

  /// Range currently drawn.
  final ChartRange selected;

  /// Chart type currently drawn.
  final ChartType type;

  /// Called when a range chip is tapped.
  final ValueChanged<ChartRange> onRangeSelected;

  /// Called when a chart type is picked.
  final ValueChanged<ChartType> onTypeSelected;

  /// Icon that stands for [type].
  static IconData iconFor(ChartType type) => switch (type) {
        ChartType.line => Icons.show_chart,
        ChartType.candle => Icons.candlestick_chart_outlined,
        ChartType.bar => Icons.bar_chart,
      };

  @override
  Widget build(BuildContext context) {
    final responsive = AppResponsive.of(context);
    final textTheme = Theme.of(context).textTheme;
    final palette = context.palette;
    return Row(
      children: <Widget>[
        for (final range in ChartRange.values)
          Padding(
            padding: EdgeInsets.only(right: responsive.width(AppDimens.spaceXs)),
            child: _RangeChip(
              label: range.label,
              selected: range == selected,
              onTap: () => onRangeSelected(range),
              textTheme: textTheme,
              palette: palette,
              responsive: responsive,
            ),
          ),
        const Spacer(),
        PopupMenuButton<ChartType>(
          initialValue: type,
          tooltip: 'Chart type',
          onSelected: onTypeSelected,
          itemBuilder: (BuildContext context) => <PopupMenuEntry<ChartType>>[
            for (final option in ChartType.values)
              PopupMenuItem<ChartType>(
                value: option,
                child: Row(
                  children: <Widget>[
                    Icon(iconFor(option), size: AppDimens.iconSm),
                    SizedBox(width: responsive.width(AppDimens.spaceSm)),
                    Text(option.label),
                    if (option == type) ...<Widget>[
                      const Spacer(),
                      Icon(Icons.check, size: AppDimens.iconSm, color: palette.brand),
                    ],
                  ],
                ),
              ),
          ],
          child: Row(
            children: <Widget>[
              Icon(iconFor(type), size: AppDimens.iconMd, color: palette.brand),
              Icon(Icons.arrow_drop_down, size: AppDimens.iconMd, color: palette.textSecondary),
            ],
          ),
        ),
      ],
    );
  }
}

class _RangeChip extends StatelessWidget {
  const _RangeChip({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.textTheme,
    required this.palette,
    required this.responsive,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final TextTheme textTheme;
  final AppPalette palette;
  final AppResponsive responsive;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimens.radiusPill),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: responsive.width(AppDimens.spaceSm),
            vertical: responsive.width(AppDimens.spaceXxs),
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppDimens.radiusPill),
            border: selected ? Border.all(color: palette.textPrimary) : null,
          ),
          child: Text(
            label,
            style: textTheme.labelSmall?.copyWith(
              color: selected ? palette.textPrimary : palette.textSecondary,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      );
}
