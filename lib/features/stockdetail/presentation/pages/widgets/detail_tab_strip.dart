import 'package:flutter/material.dart';

import '../../../../../core/constants/app_dimens.dart';
import '../../../../../core/constants/app_strings.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/utils/app_responsive.dart';

/// The Overview / Technicals / News / Events strip.
///
/// Only Overview has content behind it in this build, so the other three are
/// drawn greyed and do not change the selection.
class DetailTabStrip extends StatelessWidget {
  /// Creates the strip with Overview selected.
  const DetailTabStrip({super.key});

  @override
  Widget build(BuildContext context) {
    final responsive = AppResponsive.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.divider)),
      ),
      padding: EdgeInsets.only(left: responsive.width(AppDimens.spaceLg)),
      child: Row(
        children: <Widget>[
          for (var index = 0; index < AppStrings.detailTabs.length; index++)
            Padding(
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
                        color: index == 0
                            ? AppColors.textPrimary
                            : AppColors.textSecondary.withValues(alpha: 0.5),
                        fontWeight: index == 0 ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ),
                  Container(
                    height: responsive.width(AppDimens.borderThin),
                    width: responsive.square(AppDimens.spaceXl),
                    color: index == 0 ? AppColors.textPrimary : Colors.transparent,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
