import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/app_responsive.dart';
import '../bloc/wallet_bloc.dart';
import '../bloc/wallet_state.dart';

/// Cash balance shown in the app bar as a rounded pill, kept current by
/// [WalletBloc].
class WalletBalanceText extends StatelessWidget {
  /// Creates the pill.
  const WalletBalanceText({super.key});

  @override
  Widget build(BuildContext context) {
    final responsive = AppResponsive.of(context);
    return BlocBuilder<WalletBloc, WalletState>(
      builder: (BuildContext context, WalletState state) => switch (state) {
        WalletLoaded(:final wallet) => Container(
            padding: responsive.padding(
              horizontal: AppDimens.spaceMd,
              vertical: AppDimens.spaceXs,
            ),
            decoration: BoxDecoration(
              color: context.palette.brandTint,
              borderRadius: BorderRadius.circular(AppDimens.radiusPill),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  Icons.account_balance_wallet_outlined,
                  size: responsive.square(AppDimens.iconSm),
                  color: context.palette.brand,
                ),
                responsive.horizontalGap(AppDimens.spaceXs),
                Text(
                  AppStrings.walletAmount(wallet.balance.format()),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: context.palette.brand,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ],
            ),
          ),
        _ => const SizedBox.shrink(),
      },
    );
  }
}
