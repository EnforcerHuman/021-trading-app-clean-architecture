import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/di/injection.dart';
import '../../bloc/orders_bloc.dart';
import '../../bloc/orders_event.dart';
import 'widgets/orders_view.dart';

/// Orders tab.
///
/// Provides the BLoC and asks for the history once; the view then follows
/// changes, so an order placed from the ticket appears without a refresh.
class OrdersPage extends StatelessWidget {
  /// Creates the page.
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<OrdersBloc>(
        create: (BuildContext context) => getIt<OrdersBloc>()..add(const OrdersStarted()),
        child: const OrdersView(),
      );
}
