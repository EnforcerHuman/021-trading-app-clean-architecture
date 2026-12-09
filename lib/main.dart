import 'package:flutter/material.dart';
import 'package:hive_ce/hive.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import 'app.dart';
import 'core/di/injection.dart';
import 'core/router/app_router.dart';
import 'core/theme/theme_cubit.dart';
import 'features/market/domain/repositories/market_repository.dart';

/// Starts the app: wires dependencies, starts the mock feed and hands the router
/// to [TradingApp].
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Opens Hive's own directory (IndexedDB on web) before the container builds
  // the box the local data sources are given.
  await Hive.initFlutter();
  await configureDependencies();
  getIt<MarketRepository>().start();
  runApp(
    TradingApp(
      router: AppRouter.create(),
      themeCubit: ThemeCubit(getIt<Box<dynamic>>()),
    ),
  );
}
