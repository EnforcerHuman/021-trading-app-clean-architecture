import 'package:flutter/material.dart';

import '../constants/app_dimens.dart';
import '../utils/app_responsive.dart';

/// Centred empty state used by every list screen.
class AppEmptyState extends StatelessWidget {
  /// Creates the empty state.
  const AppEmptyState({
    required this.title,
    required this.body,
    this.icon,
    this.action,
    super.key,
  });

  /// Short headline, for example "No holdings yet".
  final String title;

  /// One or two sentences telling the person what to do next.
  final String body;

  /// Optional icon shown above the headline.
  final IconData? icon;

  /// Optional call to action shown below the body.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final responsive = AppResponsive.of(context);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: responsive.all(AppDimens.spaceXl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (icon != null) ...<Widget>[
              Icon(
                icon,
                size: responsive.square(AppDimens.iconMd * 2),
                color: colorScheme.outline,
              ),
              responsive.verticalGap(AppDimens.spaceMd),
            ],
            Text(
              title,
              style: textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            responsive.verticalGap(AppDimens.spaceSm),
            Text(
              body,
              style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
            if (action != null) ...<Widget>[
              responsive.verticalGap(AppDimens.spaceLg),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
