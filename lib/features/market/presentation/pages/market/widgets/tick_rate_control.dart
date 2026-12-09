import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/constants/app_dimens.dart';
import '../../../../../../core/constants/app_strings.dart';
import '../../../../../../core/theme/app_palette.dart';
import '../../../../../../core/utils/app_responsive.dart';
import '../../../../domain/market_limits.dart';
import '../../../bloc/market_bloc.dart';
import '../../../bloc/market_event.dart';

/// Debug control that changes how many ticks per second the mock feed emits.
///
/// Dragging it is what the assignment calls "raise the rate to a stress level":
/// the slider goes to 200 ticks/s and the button jumps straight to the stress
/// preset and back.
class TickRateControl extends StatelessWidget {
  /// Creates the control for the current [tickRate].
  const TickRateControl({required this.tickRate, super.key});

  /// Ticks per second the feed is emitting.
  final int tickRate;

  @override
  Widget build(BuildContext context) {
    final responsive = AppResponsive.of(context);
    final textTheme = Theme.of(context).textTheme;
    final isStress = tickRate >= MarketLimits.stressTickRate;
    return Padding(
      padding: responsive.padding(
        horizontal: AppDimens.spaceLg,
        vertical: AppDimens.spaceSm,
      ),
      child: Container(
        padding: responsive.padding(
          horizontal: AppDimens.spaceMd,
          vertical: AppDimens.spaceXs,
        ),
        decoration: BoxDecoration(
          color: context.palette.surfaceMuted,
          borderRadius: BorderRadius.circular(AppDimens.radiusPill),
        ),
        child: Row(
          children: <Widget>[
            Icon(
              Icons.bolt_rounded,
              size: responsive.square(AppDimens.iconSm),
              color: isStress ? context.palette.brand : context.palette.textSecondary,
            ),
            responsive.horizontalGap(AppDimens.spaceXs),
            Text(
              AppStrings.feedRate(tickRate),
              style: textTheme.bodySmall?.copyWith(
                color: context.palette.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
            Expanded(
              child: SizedBox(
                height: responsive.height(AppDimens.sliderHeight),
                child: Slider(
                  min: MarketLimits.minTickRate.toDouble(),
                  max: MarketLimits.maxTickRate.toDouble(),
                  divisions: MarketLimits.maxTickRate - MarketLimits.minTickRate,
                  value: tickRate
                      .clamp(MarketLimits.minTickRate, MarketLimits.maxTickRate)
                      .toDouble(),
                  onChanged: (double value) => context
                      .read<MarketBloc>()
                      .add(MarketTickRateChanged(value.round())),
                ),
              ),
            ),
            TextButton(
              onPressed: () => context.read<MarketBloc>().add(const MarketStressToggled()),
              child: Text(isStress ? AppStrings.normalLabel : AppStrings.stressLabel),
            ),
          ],
        ),
      ),
    );
  }
}
