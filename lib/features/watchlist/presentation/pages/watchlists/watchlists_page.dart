import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/di/injection.dart';
import '../../bloc/watchlist_bloc.dart';
import '../../bloc/watchlist_event.dart';
import 'widgets/watchlists_view.dart';

/// Watchlists tab.
///
/// Provides the BLoC and asks for the saved watchlists once; the view below it
/// stays free of wiring so it can be tested on its own.
class WatchlistsPage extends StatelessWidget {
  /// Creates the page.
  const WatchlistsPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<WatchlistBloc>(
        create: (BuildContext context) => getIt<WatchlistBloc>()
          ..add(const WatchlistStarted()),
        child: const WatchlistsView(),
      );
}
