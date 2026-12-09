import 'package:flutter/material.dart';

import '../../../../../core/constants/app_dimens.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/utils/app_responsive.dart';
import '../../../domain/entities/candle.dart';

/// Candlestick chart of the ticks the app has received for one symbol.
///
/// Every candle is drawn from real ticks. The mock feed carries no volume and
/// no history before the session started, so the chart draws candles only and
/// the screen says what is missing underneath.
class StockDetailChart extends StatelessWidget {
  /// Creates the chart for [candles], oldest first.
  const StockDetailChart({required this.candles, super.key});

  /// Candles to draw.
  final List<Candle> candles;

  @override
  Widget build(BuildContext context) {
    final responsive = AppResponsive.of(context);
    return SizedBox(
      height: responsive.height(AppDimens.detailChartHeight),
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

/// Paints candles scaled to the highest high and lowest low in the window.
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

    var highest = candles.first.high;
    var lowest = candles.first.low;
    for (final candle in candles) {
      if (candle.high > highest) highest = candle.high;
      if (candle.low < lowest) lowest = candle.low;
    }
    final span = (highest - lowest).toDouble();
    double yOf(int price) {
      if (span == 0) return size.height / 2;
      return size.height - ((price - lowest) / span) * size.height;
    }

    final slot = size.width / candles.length;
    final bodyWidth = slot * 0.6 < 2.5 ? 2.5 : slot * 0.6;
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
      final wickTop = yOf(candle.high);
      final wickBottom = yOf(candle.low);
      canvas.drawLine(
        Offset(centreX, wickTop),
        Offset(centreX, wickBottom - wickTop < 3 ? wickTop + 3 : wickBottom),
        wick,
      );
      final openY = yOf(candle.open);
      final closeY = yOf(candle.close);
      final top = openY < closeY ? openY : closeY;
      final height = (openY - closeY).abs() < 3 ? 3.0 : (openY - closeY).abs();
      canvas.drawRect(
        Rect.fromLTWH(centreX - bodyWidth / 2, top, bodyWidth, height),
        Paint()..color = colour,
      );
    }
  }

  @override
  bool shouldRepaint(_CandlePainter oldDelegate) =>
      oldDelegate.candles.length != candles.length ||
      (candles.isNotEmpty && oldDelegate.candles.last != candles.last) ||
      oldDelegate.up != up ||
      oldDelegate.down != down;
}
