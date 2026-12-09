import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_strings.dart';
import '../bloc/wallet_bloc.dart';
import '../bloc/wallet_state.dart';

/// Cash balance shown in the app bar, kept current by [WalletBloc].
class WalletBalanceText extends StatelessWidget {
  /// Creates the label.
  const WalletBalanceText({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WalletBloc, WalletState>(
      builder: (BuildContext context, WalletState state) => switch (state) {
        WalletLoaded(:final wallet) => Text(
            AppStrings.walletAmount(wallet.balance.format()),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        _ => const SizedBox.shrink(),
      },
    );
  }
}
