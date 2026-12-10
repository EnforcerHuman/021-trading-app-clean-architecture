import 'package:flutter/material.dart';

import '../constants/app_dimens.dart';
import '../utils/app_responsive.dart';

/// A small line chart of the most recent prices of one symbol.
///
/// It is drawn from the same ticks the row's price comes from, so the line and
/// the number can never disagree. With fewer than two points it draws a flat
/// line instead of nothing, which keeps the row layout stable while a symbol
/// warms up.
class Sparkline extends StatelessWidget {
  /// Creates the sparkline for [prices], oldest first.
  const Sparkline({
    required this.prices,
    required this.color,
    this.width,
    this.height,
    this.filled = false,
    super.key,
  });

  /// Recent prices in paise, oldest first.
  final List<int> prices;

  /// Line colour, normally the direction of the move over the window.
  final Color color;

  /// Width override; the row default is used when this is null.
  final double? width;

  /// Height override; the row default is used when this is null.
  final double? height;

  /// Whether to shade the area under the line, as a bigger chart does.
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final responsive = AppResponsive.of(context);
    return SizedBox(
      width: responsive.width(width ?? AppDimens.sparkWidth),
      height: responsive.height(height ?? AppDimens.sparkHeight),
      child: CustomPaint(
        painter: _SparklinePainter(
          prices: prices,
          color: color,
          filled: filled,
          strokeWidth: responsive.width(AppDimens.borderThin * 1.5),
        ),
      ),
    );
  }
}

/// Paints [Sparkline.prices] as a normalised polyline.
class _SparklinePainter extends CustomPainter {
  const _SparklinePainter({
    required this.prices,
    required this.color,
    required this.filled,
    required this.strokeWidth,
  });

  final List<int> prices;
  final Color color;
  final bool filled;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    // The box the caller gives us is the whole room the line gets. Clip to it
    // and keep the stroke inside it, so a busy line can never bleed into the
    // price column sitting next to it.
    canvas.clipRect(Offset.zero & size);
    final inset = strokeWidth / 2;
    final left = inset;
    final right = size.width - inset;
    final top = inset;
    final bottom = size.height - inset;
    if (right <= left || bottom <= top) return;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    if (prices.length < 2) {
      canvas.drawLine(
        Offset(left, size.height / 2),
        Offset(right, size.height / 2),
        paint,
      );
      return;
    }

    var lowest = prices.first;
    var highest = prices.first;
    for (final price in prices) {
      if (price < lowest) lowest = price;
      if (price > highest) highest = price;
    }
    final span = (highest - lowest).toDouble();
    final stepX = (right - left) / (prices.length - 1);
    final path = Path();
    for (var index = 0; index < prices.length; index++) {
      final ratio = span == 0 ? 0.5 : (prices[index] - lowest) / span;
      final x = left + stepX * index;
      final y = bottom - (ratio * (bottom - top));
      if (index == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, paint);
    if (!filled) return;
    final area = Path.from(path)
      ..lineTo(right, size.height)
      ..lineTo(left, size.height)
      ..close();
    canvas.drawPath(
      area,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            color.withValues(alpha: AppDimens.chartFillOpacity),
            color.withValues(alpha: 0),
          ],
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(_SparklinePainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.filled != filled ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.prices.length != prices.length ||
      (prices.isNotEmpty && oldDelegate.prices.last != prices.last);
}
