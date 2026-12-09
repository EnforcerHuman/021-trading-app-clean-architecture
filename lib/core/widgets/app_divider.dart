import 'package:flutter/material.dart';

import '../constants/app_dimens.dart';
import '../utils/app_responsive.dart';

/// A hairline separator inset from the left edge, the way list rows in a
/// broking app are separated.
///
/// Used instead of a bare `Divider` so the inset comes from the design tokens
/// and scales with the screen like every other measurement.
class AppDivider extends StatelessWidget {
  /// Creates the separator.
  const AppDivider({this.inset = AppDimens.spaceLg, super.key});

  /// How far the line starts from the left edge.
  final double inset;

  @override
  Widget build(BuildContext context) {
    final responsive = AppResponsive.of(context);
    return Divider(
      height: AppDimens.dividerThickness,
      thickness: AppDimens.dividerThickness,
      indent: responsive.width(inset),
      color: Theme.of(context).colorScheme.outlineVariant,
    );
  }
}
