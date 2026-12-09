import 'package:flutter/material.dart';

import '../../../../../core/constants/app_dimens.dart';
import '../../../../../core/constants/app_strings.dart';
import '../../../../../core/entities/money.dart';
import '../../../../../core/theme/app_palette.dart';
import '../../../../../core/utils/app_responsive.dart';

/// The day's low-to-high block, with a marker showing where the price sits.
///
/// Both figures come from the ticks this session actually produced, so the
/// marker can never sit outside the bar.
class DetailPerformanceBlock extends StatelessWidget {
  /// Creates the block.
  const DetailPerformanceBlock({
    required this.low,
    required this.high,
    required this.lastPrice,
    required this.weekLow,
    required this.weekHigh,
    super.key,
  });

  /// Lowest price seen this session.
  final Money low;

  /// Highest price seen this session.
  final Money high;

  /// Latest price, placed on both bars.
  final Money lastPrice;

  /// Lowest price of the last 52 weeks.
  final Money weekLow;

  /// Highest price of the last 52 weeks.
  final Money weekHigh;

  @override
  Widget build(BuildContext context) {
    final responsive = AppResponsive.of(context);
    final textTheme = Theme.of(context).textTheme;
    final span = high.paise - low.paise;
    final fraction = span <= 0 ? 0.5 : ((lastPrice.paise - low.paise) / span).clamp(0.0, 1.0);
    final weekSpan = weekHigh.paise - weekLow.paise;
    final weekFraction = weekSpan <= 0
        ? 0.5
        : ((lastPrice.paise - weekLow.paise) / weekSpan).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Text(
              AppStrings.performanceLabel,
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            SizedBox(width: responsive.width(AppDimens.spaceSm)),
            Icon(Icons.info_outline, size: AppDimens.iconSm, color: context.palette.textSecondary),
          ],
        ),
        SizedBox(height: responsive.width(AppDimens.spaceMd)),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            _LabelledValue(label: AppStrings.todaysLowLabel, value: low),
            _LabelledValue(label: AppStrings.todaysHighLabel, value: high, alignEnd: true),
          ],
        ),
        SizedBox(height: responsive.width(AppDimens.spaceMd)),
        _RangeTrack(fraction: fraction),
        SizedBox(height: responsive.height(AppDimens.spaceXl)),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            _LabelledValue(label: AppStrings.weekLowLabel, value: weekLow),
            _LabelledValue(label: AppStrings.weekHighLabel, value: weekHigh, alignEnd: true),
          ],
        ),
        SizedBox(height: responsive.height(AppDimens.spaceMd)),
        _RangeTrack(fraction: weekFraction),
      ],
    );
  }
}

class _LabelledValue extends StatelessWidget {
  const _LabelledValue({required this.label, required this.value, this.alignEnd = false});

  final String label;
  final Money value;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: textTheme.bodySmall?.copyWith(color: context.palette.textSecondary),
        ),
        Text(
          value.format(),
          style: textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
            fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _RangeTrack extends StatelessWidget {
  const _RangeTrack({required this.fraction});

  final double fraction;

  @override
  Widget build(BuildContext context) {
    final responsive = AppResponsive.of(context);
    final markerSize = responsive.square(AppDimens.rangeMarkerSize);
    return SizedBox(
      height: markerSize,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final usable = constraints.maxWidth - markerSize;
          return Stack(
            children: <Widget>[
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  height: responsive.square(AppDimens.rangeTrackHeight),
                  decoration: BoxDecoration(
                    color: context.palette.divider,
                    borderRadius: BorderRadius.circular(AppDimens.radiusPill),
                  ),
                ),
              ),
              Positioned(
                left: usable * fraction,
                child: CustomPaint(
                  size: Size(markerSize, markerSize),
                  painter: _MarkerPainter(colour: context.palette.textPrimary),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// The little triangle that sits on the track.
class _MarkerPainter extends CustomPainter {
  const _MarkerPainter({required this.colour});

  final Color colour;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = colour);
  }

  @override
  bool shouldRepaint(_MarkerPainter oldDelegate) => oldDelegate.colour != colour;
}
