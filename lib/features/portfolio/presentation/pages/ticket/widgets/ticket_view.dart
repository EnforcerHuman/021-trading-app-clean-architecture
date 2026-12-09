import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../core/constants/app_dimens.dart';
import '../../../../../../core/constants/app_strings.dart';
import '../../../../../../core/router/app_routes.dart';
import '../../../../../../core/theme/app_colors.dart';
import '../../../../../../core/utils/app_responsive.dart';
import '../../../../../../core/widgets/app_error_view.dart';
import '../../../../../../core/widgets/app_loading_view.dart';
import '../../../bloc/ticket_bloc.dart';
import '../../../bloc/ticket_event.dart';
import '../../../bloc/ticket_state.dart';
import 'ticket_chart.dart';
import 'ticket_quantity_field.dart';
import 'ticket_side_selector.dart';
import 'ticket_summary.dart';

/// Body of the trade ticket.
class TicketView extends StatelessWidget {
  /// Creates the view for [symbol].
  const TicketView({required this.symbol, super.key});

  /// Symbol being traded.
  final String symbol;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.ticketTitleFor(symbol))),
      body: BlocConsumer<TicketBloc, TicketState>(
        listenWhen: (TicketState previous, TicketState current) => current is TicketPlaced,
        listener: (BuildContext context, TicketState state) {
          if (state is! TicketPlaced) return;
          context.pushReplacement(AppRoutes.confirmation(state.order.id));
        },
        builder: (BuildContext context, TicketState state) => switch (state) {
          TicketLoading() || TicketPlaced() => const AppLoadingView(),
          TicketFailure(:final String message) => AppErrorView(message: message),
          TicketReady ready => _TicketBody(ready: ready),
        },
      ),
    );
  }
}

/// The ticket once it has a price and a balance.
class _TicketBody extends StatelessWidget {
  const _TicketBody({required this.ready});

  final TicketReady ready;

  @override
  Widget build(BuildContext context) {
    final responsive = AppResponsive.of(context);
    final textTheme = Theme.of(context).textTheme;
    return ListView(
      padding: responsive.all(AppDimens.spaceLg),
      children: <Widget>[
        _PriceCard(ready: ready),
        responsive.verticalGap(AppDimens.spaceLg),
        TicketSideSelector(side: ready.side),
        responsive.verticalGap(AppDimens.spaceLg),
        TicketQuantityField(
          quantityText: ready.quantityText,
          errorText: ready.quantityError,
        ),
        responsive.verticalGap(AppDimens.spaceLg),
        TicketSummary(ready: ready),
        if (ready.submitError != null) ...<Widget>[
          responsive.verticalGap(AppDimens.spaceMd),
          Text(
            ready.submitError!,
            style: textTheme.bodySmall?.copyWith(color: AppColors.loss),
          ),
        ],
        responsive.verticalGap(AppDimens.spaceLg),
        SizedBox(
          height: responsive.height(AppDimens.buttonHeight),
          child: FilledButton(
            onPressed: ready.canSubmit
                ? () => context.read<TicketBloc>().add(const TicketSubmitted())
                : null,
            child: Text(ready.isSubmitting ? AppStrings.placingOrder : AppStrings.placeOrder),
          ),
        ),
      ],
    );
  }
}

/// Symbol, live price, change and the recent price chart, all in one card.
class _PriceCard extends StatelessWidget {
  const _PriceCard({required this.ready});

  final TicketReady ready;

  @override
  Widget build(BuildContext context) {
    final responsive = AppResponsive.of(context);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final price = ready.lastTradedPrice;
    return Container(
      padding: responsive.all(AppDimens.cardPadding),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(responsive.radius(AppDimens.radiusMd)),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(ready.symbol, style: textTheme.titleMedium),
                    responsive.verticalGap(AppDimens.spaceXxs),
                    Text(
                      AppStrings.lastTradedPriceShort,
                      style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              if (price != null)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Text(
                      price.format(),
                      style: textTheme.titleLarge?.copyWith(
                        fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
                      ),
                    ),
                    responsive.verticalGap(AppDimens.spaceXxs),
                    Text(
                      AppStrings.liveBadge,
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.gain,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
            ],
          ),
          responsive.verticalGap(AppDimens.spaceMd),
          TicketChart(symbol: ready.symbol),
        ],
      ),
    );
  }
}
