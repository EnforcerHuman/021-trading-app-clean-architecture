import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/constants/app_dimens.dart';
import '../../../../../../core/constants/app_strings.dart';
import '../../../../../../core/theme/app_palette.dart';
import '../../../../../../core/utils/app_responsive.dart';
import '../../../../domain/entities/trade_order.dart';
import '../../../bloc/ticket_bloc.dart';
import '../../../bloc/ticket_event.dart';

/// Buy / sell switch drawn as two halves of one pill.
///
/// The selected half is tinted in the colour the side means: green for buy, red
/// for sell, which is how a broking app signals the action before it is taken.
class TicketSideSelector extends StatelessWidget {
  /// Creates the selector for the current [side].
  const TicketSideSelector({required this.side, super.key});

  /// Side currently selected.
  final OrderSide side;

  @override
  Widget build(BuildContext context) {
    final responsive = AppResponsive.of(context);
    return Container(
      padding: responsive.all(AppDimens.spaceXs),
      decoration: BoxDecoration(
        color: context.palette.surfaceMuted,
        borderRadius: BorderRadius.circular(AppDimens.radiusPill),
      ),
      child: Row(
        children: <Widget>[
          _SideButton(
            label: AppStrings.buy,
            icon: Icons.trending_up_rounded,
            isSelected: side == OrderSide.buy,
            color: context.palette.gain,
            tint: context.palette.gainTint,
            onTap: () => _select(context, OrderSide.buy),
          ),
          _SideButton(
            label: AppStrings.sell,
            icon: Icons.trending_down_rounded,
            isSelected: side == OrderSide.sell,
            color: context.palette.loss,
            tint: context.palette.lossTint,
            onTap: () => _select(context, OrderSide.sell),
          ),
        ],
      ),
    );
  }

  void _select(BuildContext context, OrderSide next) {
    if (next == side) return;
    context.read<TicketBloc>().add(TicketSideChanged(next));
  }
}

/// One half of the switch.
class _SideButton extends StatelessWidget {
  const _SideButton({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.color,
    required this.tint,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isSelected;
  final Color color;
  final Color tint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final responsive = AppResponsive.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: AppDimens.flashFadeMs),
          height: responsive.height(AppDimens.buttonHeight * 0.75),
          decoration: BoxDecoration(
            color: isSelected ? tint : Colors.transparent,
            borderRadius: BorderRadius.circular(AppDimens.radiusPill),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(
                icon,
                size: responsive.square(AppDimens.iconMd),
                color: isSelected ? color : context.palette.textSecondary,
              ),
              responsive.horizontalGap(AppDimens.spaceXs),
              Text(
                label,
                style: textTheme.labelMedium?.copyWith(
                  color: isSelected ? color : context.palette.textSecondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
