import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/constants/app_dimens.dart';
import '../../../../../core/constants/app_strings.dart';
import '../../../../../core/utils/app_responsive.dart';
import '../../../../portfolio/presentation/widgets/wallet_balance_text.dart';

/// The shell every tab is drawn inside: title, wallet balance and the tab bar.
///
/// The four tabs are branches of one `StatefulShellRoute`, so each keeps its
/// scroll position and state when the person switches away and back.
class HomePage extends StatelessWidget {
  /// Creates the shell.
  const HomePage({required this.navigationShell, super.key});

  /// The router's shell controller.
  final StatefulNavigationShell navigationShell;

  static const List<String> _titles = <String>[
    AppStrings.tabWatchlists,
    AppStrings.tabMarket,
    AppStrings.tabHoldings,
    AppStrings.tabOrders,
    AppStrings.tabProfile,
  ];

  @override
  Widget build(BuildContext context) {
    final responsive = AppResponsive.of(context);
    return Scaffold(
      appBar: AppBar(
        titleSpacing: responsive.width(AppDimens.spaceLg),
        title: Text(_titles[navigationShell.currentIndex]),
        actions: <Widget>[
          Padding(
            padding: responsive.padding(horizontal: AppDimens.spaceLg),
            child: const Center(child: WalletBalanceText()),
          ),
        ],
      ),
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (int index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.star_border_rounded),
            selectedIcon: Icon(Icons.star_rounded),
            label: AppStrings.tabWatchlists,
          ),
          NavigationDestination(
            icon: Icon(Icons.show_chart_rounded),
            selectedIcon: Icon(Icons.stacked_line_chart_rounded),
            label: AppStrings.tabMarket,
          ),
          NavigationDestination(
            icon: Icon(Icons.pie_chart_outline_rounded),
            selectedIcon: Icon(Icons.pie_chart_rounded),
            label: AppStrings.tabHoldings,
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long_rounded),
            label: AppStrings.tabOrders,
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: AppStrings.tabProfile,
          ),
        ],
      ),
    );
  }
}
