import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/constants/app_strings.dart';
import '../../../../../core/di/injection.dart';
import '../../../domain/entities/trade_order.dart';
import '../../bloc/ticket_bloc.dart';
import '../../bloc/ticket_event.dart';
import 'widgets/ticket_view.dart';

/// Trade ticket for one symbol.
///
/// The symbol arrives as a route parameter, so the page only has to hand it to
/// the BLoC; nothing heavy travels through navigation.
class TicketPage extends StatelessWidget {
  /// Creates the page for [symbol].
  const TicketPage({required this.symbol, this.side, super.key});

  /// Symbol pre-filled from the row that was tapped.
  final String symbol;

  /// `sell` or `buy` when the stock detail screen chose a side for the ticket.
  final String? side;

  @override
  Widget build(BuildContext context) => BlocProvider<TicketBloc>(
        create: (BuildContext context) => getIt<TicketBloc>()
          ..add(
            TicketStarted(
              symbol: symbol,
              side: side == AppStrings.sell ? OrderSide.sell : OrderSide.buy,
            ),
          ),
        child: TicketView(symbol: symbol),
      );
}
