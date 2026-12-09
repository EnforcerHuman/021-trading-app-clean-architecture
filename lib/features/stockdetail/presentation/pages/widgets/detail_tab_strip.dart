import 'package:flutter/material.dart';

import '../../../../../core/constants/app_dimens.dart';
import '../../../../../core/constants/app_strings.dart';
import '../../../../../core/theme/app_palette.dart';
import '../../../../../core/utils/app_responsive.dart';

/// The Overview / Technicals / News / Events strip.
///
/// Every tab is selectable; the selected one is drawn in full-strength text with
/// an underline, the others in the secondary colour.
class DetailTabStrip extends StatelessWidget {
  /// Creates the strip.
  const DetailTabStrip({required this.selected, required this.onSelected, super.key});

  /// Index of the tab showing.
  final int selected;

  /// Called when a tab is tapped.
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final responsive = AppResponsive.of(context);
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: palette.divider)),
      ),
      padding: EdgeInsets.only(left: responsive.width(AppDimens.spaceLg)),
      child: Row(
        children: <Widget>[
          for (var index = 0; index < AppStrings.detailTabs.length; index++)
            InkWell(
              onTap: () => onSelected(index),
              child: Padding(
                padding: EdgeInsets.only(right: responsive.width(AppDimens.spaceLg)),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: responsive.width(AppDimens.spaceMd),
                      ),
                      child: Text(
                        AppStrings.detailTabs[index],
                        style: textTheme.titleMedium?.copyWith(
                          color: index == selected
                              ? palette.textPrimary
                              : palette.textSecondary,
                          fontWeight:
                              index == selected ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                    ),
                    Container(
                      height: responsive.width(AppDimens.borderThin),
                      width: responsive.square(AppDimens.spaceXl),
                      color: index == selected ? palette.textPrimary : Colors.transparent,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
