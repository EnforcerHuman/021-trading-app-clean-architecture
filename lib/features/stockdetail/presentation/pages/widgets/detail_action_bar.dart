import 'package:flutter/material.dart';

import '../../../../../core/constants/app_dimens.dart';
import '../../../../../core/constants/app_strings.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/utils/app_responsive.dart';

/// The pinned Sell and Buy bar at the bottom of the stock detail screen.
///
/// Both buttons open the trade ticket for the symbol, already switched to that
/// side.
class DetailActionBar extends StatelessWidget {
  /// Creates the bar.
  const DetailActionBar({required this.onSell, required this.onBuy, super.key});

  /// Opens the ticket on the sell side.
  final VoidCallback onSell;

  /// Opens the ticket on the buy side.
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
    final responsive = AppResponsive.of(context);
    return Container(
      padding: EdgeInsets.all(responsive.width(AppDimens.spaceLg)),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: _ActionButton(
              label: AppStrings.sell,
              background: AppColors.loss,
              onPressed: onSell,
            ),
          ),
          SizedBox(width: responsive.width(AppDimens.spaceMd)),
          Expanded(
            child: _ActionButton(
              label: AppStrings.buy,
              background: AppColors.gain,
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
    required this.onPressed,
  });

  final String label;
  final Color background;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final responsive = AppResponsive.of(context);
    return SizedBox(
      height: responsive.height(AppDimens.buttonHeight),
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: background,
          foregroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: AppDimens.fontBody, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
