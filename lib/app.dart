import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_ce/hive.dart';
import 'package:go_router/go_router.dart';

import 'core/constants/app_strings.dart';
import 'core/di/injection.dart';
import 'core/storage/app_storage.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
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
  const TradingApp({required this.router, required this.themeCubit, super.key});

  /// Router built by `AppRouter.create`.
  final GoRouter router;

  /// Brightness choice, restored from storage before the app starts.
  final ThemeCubit themeCubit;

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
      child: BlocProvider<ThemeCubit>.value(
        value: themeCubit,
        child: BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (BuildContext context, ThemeMode mode) => MaterialApp.router(
            title: AppStrings.appTitle,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: mode,
            routerConfig: router,
          ),
        ),
      ),
    );
  }
}
