import 'package:flutter/material.dart';

import '../constants/app_dimens.dart';
import '../constants/app_strings.dart';
import '../theme/app_palette.dart';
import '../utils/app_responsive.dart';

/// Shows a failure message with a retry action.
class AppErrorView extends StatelessWidget {
  /// Creates the error view.
  const AppErrorView({
    required this.message,
    this.onRetry,
    super.key,
  });

  /// The message to show, already mapped from a domain failure.
  final String message;

  /// Called when the person taps retry. The button is hidden when null.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final responsive = AppResponsive.of(context);
    return Center(
      child: Padding(
        padding: responsive.all(AppDimens.spaceXl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.error_outline,
              size: responsive.square(AppDimens.iconMd * 2),
              color: context.palette.loss,
            ),
            responsive.verticalGap(AppDimens.spaceMd),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...<Widget>[
              responsive.verticalGap(AppDimens.spaceLg),
              FilledButton.tonal(
                onPressed: onRetry,
                child: const Text(AppStrings.retry),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
