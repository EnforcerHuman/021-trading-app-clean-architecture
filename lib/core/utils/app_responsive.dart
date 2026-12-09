import 'package:flutter/widgets.dart';

import '../constants/app_dimens.dart';

/// Scales design values taken from a [AppDimens.designWidth] wide layout to the
/// screen the app is running on.
///
/// Widgets ask for spacing, radii, icon sizes and bespoke font sizes through
/// this class instead of hardcoding numbers, so a row that is comfortable on a
/// small phone stays comfortable on a tablet without a second layout.
class AppResponsive {
  /// Creates a scaler for a screen [screenWidth] logical pixels wide.
  const AppResponsive({required this.screenWidth});

  /// Reads the screen width from the widget tree.
  factory AppResponsive.of(BuildContext context) =>
      AppResponsive(screenWidth: MediaQuery.sizeOf(context).width);

  /// Width of the screen being laid out.
  final double screenWidth;

  double get _factor =>
      (screenWidth / AppDimens.designWidth).clamp(AppDimens.minScale, AppDimens.maxScale).toDouble();

  /// Scales a horizontal measurement.
  double width(num value) => value * _factor;

  /// Scales a vertical measurement.
  double height(num value) => value * _factor;

  /// Scales a font size.
  double font(num value) => value * _factor;

  /// Scales a corner radius.
  double radius(num value) => value * _factor;

  /// Scales a square measurement such as an icon size.
  double square(num value) => value * _factor;

  /// Padding with the same horizontal and vertical design values on all sides.
  EdgeInsets all(num value) => EdgeInsets.all(width(value));

  /// Padding scaled per axis.
  EdgeInsets padding({num horizontal = 0, num vertical = 0}) => EdgeInsets.symmetric(
        horizontal: width(horizontal),
        vertical: height(vertical),
      );

  /// Padding scaled per side.
  EdgeInsets only({num left = 0, num top = 0, num right = 0, num bottom = 0}) => EdgeInsets.only(
        left: width(left),
        top: height(top),
        right: width(right),
        bottom: height(bottom),
      );

  /// A vertical gap.
  SizedBox verticalGap(num value) => SizedBox(height: height(value));

  /// A horizontal gap.
  SizedBox horizontalGap(num value) => SizedBox(width: width(value));
}
