import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/constants/app_dimens.dart';
import '../../../../../../core/constants/app_strings.dart';
import '../../../../../../core/utils/app_responsive.dart';
import '../../../bloc/ticket_bloc.dart';
import '../../../bloc/ticket_event.dart';

/// Quantity stepper, the way a broking app asks for it: a minus, an editable
/// number and a plus.
///
/// The field still accepts anything numeric, including a minus sign or a
/// decimal point, so the domain's validation is what rejects bad input and the
/// person sees the reason instead of a key that silently does nothing. The two
/// buttons dispatch the same event the keyboard does.
class TicketQuantityField extends StatefulWidget {
  /// Creates the stepper.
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
  void didUpdateWidget(TicketQuantityField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.quantityText != _controller.text) {
      _controller.text = widget.quantityText;
      _controller.selection = TextSelection.collapsed(offset: _controller.text.length);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final responsive = AppResponsive.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Text(AppStrings.quantityShort, style: textTheme.bodySmall),
            responsive.horizontalGap(AppDimens.spaceMd),
            Expanded(
              child: Container(
                height: responsive.height(AppDimens.stepperHeight),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(responsive.radius(AppDimens.radiusSm)),
                  border: Border.all(
                    color: widget.errorText == null
                        ? Theme.of(context).colorScheme.outlineVariant
                        : Theme.of(context).colorScheme.error,
                  ),
                ),
                child: Row(
                  children: <Widget>[
                    _StepButton(
                      icon: Icons.remove_rounded,
                      onPressed: () => _step(-1),
                      tooltip: AppStrings.quantityShort,
                    ),
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        textAlign: TextAlign.center,
                        keyboardType:
                            const TextInputType.numberWithOptions(signed: true, decimal: true),
                        inputFormatters: <TextInputFormatter>[
                          FilteringTextInputFormatter.allow(RegExp('[0-9.-]')),
                        ],
                        style: textTheme.titleMedium,
                        decoration: const InputDecoration(
                          isDense: true,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          filled: false,
                          hintText: '0',
                          contentPadding: EdgeInsets.zero,
                        ),
                        onChanged: (String value) =>
                            context.read<TicketBloc>().add(TicketQuantityChanged(value)),
                      ),
                    ),
                    _StepButton(
                      icon: Icons.add_rounded,
                      onPressed: () => _step(1),
                      tooltip: AppStrings.quantityShort,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        if (widget.errorText != null) ...<Widget>[
          responsive.verticalGap(AppDimens.spaceXs),
          Text(
            widget.errorText!,
            style: textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.error,
            ),
          ),
        ],
      ],
    );
  }

  void _step(int delta) {
    final current = int.tryParse(_controller.text.trim()) ?? 0;
    final next = (current + delta).clamp(0, 1 << 30);
    context.read<TicketBloc>().add(TicketQuantityChanged(next.toString()));
  }
}

/// One round button of the stepper.
class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, required this.onPressed, required this.tooltip});

  final IconData icon;
  final VoidCallback onPressed;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    final responsive = AppResponsive.of(context);
    return IconButton(
      onPressed: onPressed,
      icon: Icon(icon, size: responsive.square(AppDimens.iconMd)),
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
    );
  }
}
