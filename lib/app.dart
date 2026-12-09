import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'core/constants/app_strings.dart';
import 'core/di/injection.dart';
import 'core/theme/app_theme.dart';
import 'features/market/presentation/bloc/market_bloc.dart';
import 'features/market/presentation/bloc/market_event.dart';
import 'features/portfolio/presentation/bloc/wallet_bloc.dart';
import 'features/portfolio/presentation/bloc/wallet_event.dart';

/// The app widget: theme, router and the two BLoCs every screen shares.
///
/// The market and wallet BLoCs live here rather than on a page because the feed
/// and the cash balance are app wide: a watchlist row, a holding, an open
/// ticket and the app bar all read the same live values.
class TradingApp extends StatelessWidget {
  /// Creates the app.
  const TradingApp({required this.router, super.key});

  /// Router built by `AppRouter.create`.
  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: <BlocProvider<StateStreamableSource<Object?>>>[
        BlocProvider<MarketBloc>(
          create: (BuildContext context) => getIt<MarketBloc>()..add(const MarketStarted()),
        ),
        BlocProvider<WalletBloc>(
          create: (BuildContext context) => getIt<WalletBloc>()..add(const WalletStarted()),
        ),
      ],
      child: MaterialApp.router(
        title: AppStrings.appTitle,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        routerConfig: router,
      ),
    );
  }
}
