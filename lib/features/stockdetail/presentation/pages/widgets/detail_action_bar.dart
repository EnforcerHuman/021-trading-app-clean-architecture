import 'package:flutter/material.dart';

import '../../../../../core/constants/app_dimens.dart';
import '../../../../../core/constants/app_strings.dart';
import '../../../../../core/theme/app_palette.dart';
import '../../../../../core/utils/app_responsive.dart';

/// The pinned SIP, Sell and Buy bar at the bottom of the stock detail screen.
///
/// Sell and Buy open the trade ticket for the symbol on that side.
class DetailActionBar extends StatelessWidget {
  /// Creates the bar.
  const DetailActionBar({
    required this.onSell,
    required this.onBuy,
    required this.onSip,
    super.key,
  });

  /// Opens the ticket on the sell side.
  final VoidCallback onSell;

  /// Opens the ticket on the buy side.
  final VoidCallback onBuy;

  /// Tapped when the person wants a SIP.
  final VoidCallback onSip;

  @override
  Widget build(BuildContext context) {
    final responsive = AppResponsive.of(context);
    return Container(
      padding: EdgeInsets.all(responsive.width(AppDimens.spaceLg)),
      decoration: BoxDecoration(
        color: context.palette.surface,
        border: Border(top: BorderSide(color: context.palette.divider)),
      ),
      child: Row(
        children: <Widget>[
          _ActionButton(
            label: AppStrings.sipLabel,
            background: context.palette.surface,
            foreground: context.palette.textPrimary,
            bordered: true,
            expand: false,
            onPressed: onSip,
          ),
          SizedBox(width: responsive.width(AppDimens.spaceMd)),
          Expanded(
            child: _ActionButton(
              label: AppStrings.sell,
              background: context.palette.loss,
              foreground: context.palette.surface,
              onPressed: onSell,
            ),
          ),
          SizedBox(width: responsive.width(AppDimens.spaceMd)),
          Expanded(
            child: _ActionButton(
              label: AppStrings.buy,
              background: context.palette.gain,
              foreground: context.palette.surface,
              onPressed: onBuy,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.background,
    required this.foreground,
    required this.onPressed,
    this.bordered = false,
    this.expand = true,
  });

  final String label;
  final Color background;
  final Color foreground;
  final VoidCallback onPressed;
  final bool bordered;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final responsive = AppResponsive.of(context);
    final button = SizedBox(
      height: responsive.height(AppDimens.buttonHeight),
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          padding: EdgeInsets.symmetric(horizontal: responsive.width(AppDimens.spaceLg)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimens.radiusMd),
            side: bordered ? BorderSide(color: context.palette.divider) : BorderSide.none,
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: AppDimens.fontBody, fontWeight: FontWeight.w700),
        ),
      ),
    );
    return expand ? Expanded(child: button) : button;
  }
}
