import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/constants/app_strings.dart';
import '../../../../../../core/widgets/app_error_view.dart';
import '../../../../../../core/widgets/app_loading_view.dart';
import '../../../bloc/confirmation_cubit.dart';
import '../../../bloc/confirmation_state.dart';
import 'confirmation_summary.dart';

/// Body of the confirmation screen.
class ConfirmationView extends StatelessWidget {
  /// Creates the view.
  const ConfirmationView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.confirmationTitle)),
      body: BlocBuilder<ConfirmationCubit, ConfirmationState>(
        builder: (BuildContext context, ConfirmationState state) => switch (state) {
          ConfirmationLoading() => const AppLoadingView(),
          ConfirmationFailure(:final String message) => AppErrorView(message: message),
          ConfirmationLoaded(:final order) => ConfirmationSummary(order: order),
        },
      ),
    );
  }
}
