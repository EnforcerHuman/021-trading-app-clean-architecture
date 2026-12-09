import 'dart:async';

import 'package:flutter/material.dart';

import '../constants/app_dimens.dart';
import '../entities/money.dart';
import '../entities/price_direction.dart';
import '../theme/app_palette.dart';
import '../utils/app_responsive.dart';

/// Shows a price and flashes a tinted background when the value changes.
///
/// The flash is driven by this widget's own previous value, so only the cell
/// that owns the price rebuilds and flashes. That is what keeps a dense list
/// readable while ticks arrive many times a second.
class FlashPriceText extends StatefulWidget {
  /// Creates the price cell.
  const FlashPriceText({
    required this.price,
    required this.direction,
    this.style,
    super.key,
  });

  /// The amount to show.
  final Money price;

  /// Direction of the move that produced [price].
  final PriceDirection direction;

  /// Optional text style; the theme's body style is used when omitted.
  final TextStyle? style;

  @override
  State<FlashPriceText> createState() => _FlashPriceTextState();
}

class _FlashPriceTextState extends State<FlashPriceText> {
  Timer? _flashTimer;
  Color _flash = Colors.transparent;

  @override
  void didUpdateWidget(covariant FlashPriceText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.price != widget.price) _startFlash();
  }

  @override
  void dispose() {
    _flashTimer?.cancel();
    super.dispose();
  }

  void _startFlash() {
    _flashTimer?.cancel();
    final color = switch (widget.direction) {
      PriceDirection.up => context.palette.gainFlash,
      PriceDirection.down => context.palette.lossFlash,
      PriceDirection.flat => Colors.transparent,
    };
    setState(() => _flash = color);
    _flashTimer = Timer(const Duration(milliseconds: AppDimens.flashDurationMs), () {
      if (mounted) setState(() => _flash = Colors.transparent);
    });
  }

  @override
  Widget build(BuildContext context) {
    final responsive = AppResponsive.of(context);
    return AnimatedContainer(
      duration: const Duration(milliseconds: AppDimens.flashFadeMs),
      decoration: BoxDecoration(
        color: _flash,
        borderRadius: BorderRadius.circular(responsive.radius(AppDimens.radiusSm)),
      ),
      padding: responsive.padding(horizontal: AppDimens.spaceXs, vertical: AppDimens.spaceXxs),
      child: Text(
        widget.price.format(),
        style: widget.style ?? Theme.of(context).textTheme.bodyMedium,
        textAlign: TextAlign.right,
      ),
    );
  }
}
