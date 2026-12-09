import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/constants/app_strings.dart';
import '../../../bloc/ticket_bloc.dart';
import '../../../bloc/ticket_event.dart';

/// Quantity input.
///
/// The field accepts anything numeric, including a minus sign or a decimal
/// point, so the domain's validation is what rejects bad input and the person
/// sees the reason instead of a key that silently does nothing.
class TicketQuantityField extends StatefulWidget {
  /// Creates the field.
  const TicketQuantityField({required this.quantityText, this.errorText, super.key});

  /// Text the field starts with.
  final String quantityText;

  /// Inline error from the domain validation.
  final String? errorText;

  @override
  State<TicketQuantityField> createState() => _TicketQuantityFieldState();
}

class _TicketQuantityFieldState extends State<TicketQuantityField> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.quantityText);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      keyboardType: const TextInputType.numberWithOptions(signed: true, decimal: true),
      inputFormatters: <TextInputFormatter>[
        FilteringTextInputFormatter.allow(RegExp('[0-9.-]')),
      ],
      decoration: InputDecoration(
        labelText: AppStrings.quantityLabel,
        hintText: AppStrings.quantityHint,
        errorText: widget.errorText,
      ),
      onChanged: (String value) =>
          context.read<TicketBloc>().add(TicketQuantityChanged(value)),
    );
  }
}
