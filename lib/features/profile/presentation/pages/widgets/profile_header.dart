import 'package:flutter/material.dart';

import '../../../../../core/constants/app_dimens.dart';
import '../../../../../core/theme/app_palette.dart';
import '../../../../../core/utils/app_responsive.dart';

/// Avatar, name and account line at the top of the profile screen.
class ProfileHeader extends StatelessWidget {
  /// Creates the header.
  const ProfileHeader({required this.name, required this.subtitle, super.key});

  /// Name shown under the avatar.
  final String name;

  /// Line under the name, usually the account label.
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final responsive = AppResponsive.of(context);
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final initials = name
        .split(' ')
        .where((String part) => part.isNotEmpty)
        .take(2)
        .map((String part) => part[0].toUpperCase())
        .join();
    return Row(
      children: <Widget>[
        Container(
          width: responsive.square(AppDimens.profileAvatarSize),
          height: responsive.square(AppDimens.profileAvatarSize),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: palette.brandTint,
            shape: BoxShape.circle,
          ),
          child: Text(
            initials,
            style: textTheme.titleMedium?.copyWith(
              color: palette.brand,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        SizedBox(width: responsive.width(AppDimens.spaceLg)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                name,
                style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(
                subtitle,
                style: textTheme.bodySmall?.copyWith(color: palette.textSecondary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
