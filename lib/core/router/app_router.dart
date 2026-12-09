import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../features/home/presentation/pages/home/home_page.dart';
import '../../features/market/presentation/pages/market/market_page.dart';
import '../../features/portfolio/presentation/pages/confirmation/confirmation_page.dart';
import '../../features/portfolio/presentation/pages/holdings/holdings_page.dart';
import '../../features/portfolio/presentation/pages/orders/orders_page.dart';
import '../../features/portfolio/presentation/pages/ticket/ticket_page.dart';
import '../../features/profile/presentation/pages/profile_info_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/stockdetail/presentation/pages/stock_detail_page.dart';
import '../../features/watchlist/presentation/pages/watchlists/watchlists_page.dart';
import 'app_routes.dart';

/// Builds the app's single router.
///
/// The four tabs are branches of a `StatefulShellRoute`, which keeps each tab's
/// state alive while the person moves between them. The ticket and the
/// confirmation are pushed on top of the shell and only ever receive an id.
abstract final class AppRouter {
  /// Creates the router used by `MaterialApp.router`.
  static GoRouter create() => GoRouter(
        initialLocation: AppRoutes.watchlists,
        routes: <RouteBase>[
          StatefulShellRoute.indexedStack(
            builder: (
              BuildContext context,
              GoRouterState state,
              StatefulNavigationShell navigationShell,
            ) =>
                HomePage(navigationShell: navigationShell),
            branches: <StatefulShellBranch>[
              StatefulShellBranch(
                routes: <RouteBase>[
                  GoRoute(
                    path: AppRoutes.watchlists,
                    builder: (BuildContext context, GoRouterState state) =>
                        const WatchlistsPage(),
                  ),
                ],
              ),
              StatefulShellBranch(
                routes: <RouteBase>[
                  GoRoute(
                    path: AppRoutes.market,
                    builder: (BuildContext context, GoRouterState state) => const MarketPage(),
                  ),
                ],
              ),
              StatefulShellBranch(
                routes: <RouteBase>[
                  GoRoute(
                    path: AppRoutes.holdings,
                    builder: (BuildContext context, GoRouterState state) => const HoldingsPage(),
                  ),
                ],
              ),
              StatefulShellBranch(
                routes: <RouteBase>[
                  GoRoute(
                    path: AppRoutes.orders,
                    builder: (BuildContext context, GoRouterState state) => const OrdersPage(),
                  ),
                ],
              ),
              StatefulShellBranch(
                routes: <RouteBase>[
                  GoRoute(
                    path: AppRoutes.profile,
                    builder: (BuildContext context, GoRouterState state) => const ProfilePage(),
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: AppRoutes.profileInfoPattern,
            builder: (BuildContext context, GoRouterState state) =>
                ProfileInfoPage(slug: state.pathParameters['slug']!),
          ),
          GoRoute(
            path: AppRoutes.stockDetailPattern,
            builder: (BuildContext context, GoRouterState state) {
              final symbol = state.pathParameters['symbol']!;
              // Keyed by symbol so a different stock builds a fresh page instead
              // of reusing the previous stock's subscription and header.
              return StockDetailPage(key: ValueKey<String>(symbol), symbol: symbol);
            },
          ),
          GoRoute(
            path: AppRoutes.ticketPattern,
            builder: (BuildContext context, GoRouterState state) => TicketPage(
              symbol: state.pathParameters['symbol']!,
              side: state.uri.queryParameters['side'],
            ),
          ),
          GoRoute(
            path: AppRoutes.confirmationPattern,
            builder: (BuildContext context, GoRouterState state) =>
                ConfirmationPage(orderId: state.pathParameters['orderId']!),
          ),
        ],
      );
}
