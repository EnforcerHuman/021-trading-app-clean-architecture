import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/constants/app_strings.dart';
import '../../../../domain/entities/trade_order.dart';
import '../../../bloc/ticket_bloc.dart';
import '../../../bloc/ticket_event.dart';

/// Buy / sell switch.
class TicketSideSelector extends StatelessWidget {
  /// Creates the selector for the current [side].
  const TicketSideSelector({required this.side, super.key});

  /// Side currently selected.
  final OrderSide side;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<OrderSide>(
      segments: const <ButtonSegment<OrderSide>>[
        ButtonSegment<OrderSide>(
          value: OrderSide.buy,
          label: Text(AppStrings.buy),
          icon: Icon(Icons.trending_up),
        ),
        ButtonSegment<OrderSide>(
          value: OrderSide.sell,
          label: Text(AppStrings.sell),
          icon: Icon(Icons.trending_down),
        ),
      ],
      selected: <OrderSide>{side},
      onSelectionChanged: (Set<OrderSide> selection) =>
          context.read<TicketBloc>().add(TicketSideChanged(selection.first)),
    );
  }
}
