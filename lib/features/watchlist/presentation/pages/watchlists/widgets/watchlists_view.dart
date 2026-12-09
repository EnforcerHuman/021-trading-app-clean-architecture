import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/constants/app_dimens.dart';
import '../../../../../../core/constants/app_strings.dart';
import '../../../../../../core/utils/app_responsive.dart';
import '../../../../../../core/widgets/app_empty_state.dart';
import '../../../../../../core/widgets/app_error_view.dart';
import '../../../../../../core/widgets/app_loading_view.dart';
import '../../../../domain/entities/watchlist.dart';
import '../../../bloc/watchlist_bloc.dart';
import '../../../bloc/watchlist_event.dart';
import '../../../bloc/watchlist_state.dart';
import 'watchlist_name_dialog.dart';
import 'watchlist_section.dart';

/// Body of the watchlists tab.
class WatchlistsView extends StatelessWidget {
  /// Creates the view.
  const WatchlistsView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<WatchlistBloc, WatchlistState>(
      listenWhen: (WatchlistState previous, WatchlistState current) =>
          _actionError(current) != _actionError(previous),
      listener: (BuildContext context, WatchlistState state) {
        final error = _actionError(state);
        if (error == null) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
      },
      builder: (BuildContext context, WatchlistState state) => switch (state) {
        WatchlistInitial() || WatchlistLoading() => const AppLoadingView(),
        WatchlistFailure(:final String message) => AppErrorView(
            message: message,
            onRetry: () => context.read<WatchlistBloc>().add(const WatchlistRetryRequested()),
          ),
        WatchlistLoaded(:final List<Watchlist> watchlists) => _LoadedBody(watchlists: watchlists),
      },
    );
  }

  static String? _actionError(WatchlistState state) => switch (state) {
        WatchlistLoaded(:final String? actionError) => actionError,
        _ => null,
      };
}

/// Watchlists once they are loaded: one section per list, or the empty state.
class _LoadedBody extends StatelessWidget {
  const _LoadedBody({required this.watchlists});

  final List<Watchlist> watchlists;

  @override
  Widget build(BuildContext context) {
    final responsive = AppResponsive.of(context);
    if (watchlists.isEmpty) {
      return AppEmptyState(
        icon: Icons.star_border,
        title: AppStrings.emptyWatchlistsTitle,
        body: AppStrings.emptyWatchlistsBody,
        action: FilledButton.tonal(
          onPressed: () => _createWatchlist(context),
          child: const Text(AppStrings.newWatchlist),
        ),
      );
    }
    return ListView(
      padding: responsive.padding(vertical: AppDimens.spaceSm),
      children: <Widget>[
        for (final watchlist in watchlists)
          WatchlistSection(key: ValueKey<String>(watchlist.id), watchlist: watchlist),
        Padding(
          padding: responsive.padding(
            horizontal: AppDimens.spaceLg,
            vertical: AppDimens.spaceMd,
          ),
          child: OutlinedButton.icon(
            onPressed: () => _createWatchlist(context),
            icon: const Icon(Icons.add),
            label: const Text(AppStrings.newWatchlist),
          ),
        ),
      ],
    );
  }

  Future<void> _createWatchlist(BuildContext context) async {
    final name = await showWatchlistNameDialog(
      context: context,
      title: AppStrings.newWatchlist,
      confirmLabel: AppStrings.save,
    );
    if (name == null || !context.mounted) return;
    context.read<WatchlistBloc>().add(WatchlistCreated(name));
  }
}
