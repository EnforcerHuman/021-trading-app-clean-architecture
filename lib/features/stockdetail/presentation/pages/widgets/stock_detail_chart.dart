import 'package:flutter/material.dart';

import '../../../../../core/constants/app_dimens.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/utils/app_responsive.dart';
import '../../../domain/entities/candle.dart';

/// Candlestick chart with the volume bars that go with it.
///
/// Candles take the top of the box and volume bars sit underneath, one bar per
/// candle, scaled to the busiest candle in the window.
class StockDetailChart extends StatelessWidget {
  /// Creates the chart for [candles], oldest first.
  const StockDetailChart({required this.candles, this.height, super.key});

  /// Candles to draw.
  final List<Candle> candles;

  /// Overrides the default height, used by the expanded view.
  final double? height;

  @override
  Widget build(BuildContext context) {
    final responsive = AppResponsive.of(context);
    return SizedBox(
      height: height ?? responsive.height(AppDimens.detailChartHeight),
      width: double.infinity,
      child: CustomPaint(
        painter: _CandlePainter(
          candles: candles,
          up: AppColors.gain,
          down: AppColors.loss,
          flat: AppColors.flat,
        ),
      ),
    );
  }
}

/// Paints candles over their volume bars.
class _CandlePainter extends CustomPainter {
  const _CandlePainter({
    required this.candles,
    required this.up,
    required this.down,
    required this.flat,
  });

  final List<Candle> candles;
  final Color up;
  final Color down;
  final Color flat;

  @override
  void paint(Canvas canvas, Size size) {
    if (candles.isEmpty || size.width <= 0 || size.height <= 0) return;

    final volumeHeight = size.height * 0.2;
    final priceHeight = size.height - volumeHeight - 6;

    var highest = candles.first.high;
    var lowest = candles.first.low;
    var busiest = candles.first.volume;
    for (final candle in candles) {
      if (candle.high > highest) highest = candle.high;
      if (candle.low < lowest) lowest = candle.low;
      if (candle.volume > busiest) busiest = candle.volume;
    }
    final span = (highest - lowest).toDouble();
    double yOf(int price) {
      if (span == 0) return priceHeight / 2;
      return priceHeight - ((price - lowest) / span) * priceHeight;
    }

    final slot = size.width / candles.length;
    // Thin bodies with a real gap, the way a candlestick chart is read.
    final bodyWidth = (slot - 2).clamp(2.0, 5.0);
    for (var index = 0; index < candles.length; index++) {
      final candle = candles[index];
      final colour = candle.high == candle.low
          ? flat
          : candle.isUp
              ? up
              : down;
      final wick = Paint()
        ..color = colour
        ..strokeWidth = 1
        ..strokeCap = StrokeCap.round;
      final centreX = slot * index + slot / 2;
      final openY = yOf(candle.open);
      final closeY = yOf(candle.close);
      final top = openY < closeY ? openY : closeY;
      final height = (openY - closeY).abs() < 2 ? 2.0 : (openY - closeY).abs();
      // Wicks run from the high to the top of the body and from the bottom of
      // the body to the low, with a visible stub either side of the body.
      canvas.drawLine(
        Offset(centreX, yOf(candle.high)),
        Offset(centreX, (top - 5).clamp(0.0, priceHeight)),
        wick,
      );
      canvas.drawLine(
        Offset(centreX, top + height),
        Offset(centreX, (top + height + 5).clamp(0.0, priceHeight)),
        wick,
      );
      canvas.drawRect(
        Rect.fromLTWH(centreX - bodyWidth / 2, top, bodyWidth, height),
        Paint()..color = colour,
      );

      // Volume bar for the same run, in the strip under the candles.
      if (busiest > 0) {
        final barHeight = volumeHeight * candle.volume / busiest;
        canvas.drawRect(
          Rect.fromLTWH(
            centreX - bodyWidth / 2,
            size.height - barHeight,
            bodyWidth,
            barHeight,
          ),
          Paint()..color = colour.withValues(alpha: 0.45),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_CandlePainter oldDelegate) =>
      oldDelegate.candles.length != candles.length ||
      (candles.isNotEmpty && oldDelegate.candles.last != candles.last) ||
      oldDelegate.up != up ||
      oldDelegate.down != down;
}
