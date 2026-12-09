import 'package:flutter/material.dart';

import '../../../../../core/constants/app_dimens.dart';
import '../../../../../core/theme/app_palette.dart';
import '../../../../../core/utils/app_responsive.dart';

/// One row of the profile menu.
typedef ProfileMenuItem = ({String label, String? trailing, VoidCallback onTap});

/// A rounded card of menu rows, the way Groww groups its account actions.
class ProfileMenuGroup extends StatelessWidget {
  /// Creates the group.
  const ProfileMenuGroup({required this.items, super.key});

  /// Rows in this group, in reading order.
  final List<ProfileMenuItem> items;

  @override
  Widget build(BuildContext context) {
    final responsive = AppResponsive.of(context);
    final palette = context.palette;
    return Container(
      decoration: BoxDecoration(
        color: palette.surfaceMuted,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
      ),
      child: Column(
        children: <Widget>[
          for (var index = 0; index < items.length; index++) ...<Widget>[
            InkWell(
              onTap: items[index].onTap,
              borderRadius: BorderRadius.circular(AppDimens.radiusMd),
              child: Padding(
                padding: responsive.padding(
                  horizontal: AppDimens.spaceLg,
                  vertical: AppDimens.spaceLg,
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        items[index].label,
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(color: palette.textPrimary),
                      ),
                    ),
                    if (items[index].trailing != null)
                      Text(
                        items[index].trailing!,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: palette.textSecondary),
                      ),
                    SizedBox(width: responsive.width(AppDimens.spaceSm)),
                    Icon(
                      Icons.chevron_right,
                      size: AppDimens.iconMd,
                      color: palette.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
            if (index != items.length - 1)
              Divider(height: AppDimens.dividerThickness, color: palette.divider),
          ],
        ],
      ),
    );
  }
}
