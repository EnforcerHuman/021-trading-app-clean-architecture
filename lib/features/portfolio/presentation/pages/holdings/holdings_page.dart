import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/di/injection.dart';
import '../../bloc/holdings_bloc.dart';
import '../../bloc/holdings_event.dart';
import 'widgets/holdings_view.dart';

/// Holdings tab.
///
/// Provides the BLoC and asks for live positions once.
class HoldingsPage extends StatelessWidget {
  /// Creates the page.
  const HoldingsPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<HoldingsBloc>(
        create: (BuildContext context) => getIt<HoldingsBloc>()
          ..add(const HoldingsStarted()),
        child: const HoldingsView(),
      );
}
