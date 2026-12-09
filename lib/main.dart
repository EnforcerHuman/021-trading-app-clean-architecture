import 'package:flutter/material.dart';

import 'app.dart';
import 'core/di/injection.dart';
import 'core/router/app_router.dart';
import 'features/market/domain/repositories/market_repository.dart';

/// Starts the app: wires dependencies, starts the mock feed and hands the router
/// to [TradingApp].
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  getIt<MarketRepository>().start();
  runApp(TradingApp(router: AppRouter.create()));
}
