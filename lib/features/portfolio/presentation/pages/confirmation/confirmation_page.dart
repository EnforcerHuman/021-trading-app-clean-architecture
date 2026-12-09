import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/di/injection.dart';
import '../../bloc/confirmation_cubit.dart';
import 'widgets/confirmation_view.dart';

/// Confirmation shown after an order is filled.
///
/// Addressed by order id, so it still works if the app is restarted on that
/// route or the order is opened from somewhere else later.
class ConfirmationPage extends StatelessWidget {
  /// Creates the page for [orderId].
  const ConfirmationPage({required this.orderId, super.key});

  /// Order to show.
  final String orderId;

  @override
  Widget build(BuildContext context) => BlocProvider<ConfirmationCubit>(
        create: (BuildContext context) => getIt<ConfirmationCubit>()..load(orderId),
        child: const ConfirmationView(),
      );
}
