import 'package:flutter/material.dart';

import '../../../../../../core/constants/app_dimens.dart';
import '../../../../../../core/entities/money.dart';
import '../../../../../../core/theme/app_palette.dart';
import '../../../../../../core/widgets/flash_price_text.dart';
import '../../../../domain/entities/quote.dart';

/// The right hand side of a quote row: last traded price with its flash, then
/// change and change % coloured by direction.
///
/// Shared by the market list and watchlist rows so a price always looks and
/// behaves the same wherever it appears.
class PriceChangeCell extends StatelessWidget {
  /// Creates the cell for [quote].
  const PriceChangeCell({required this.quote, super.key});

  /// The quote to render.
  final Quote quote;

  static TextStyle _numericStyle(AppPalette palette) => TextStyle(
        fontSize: AppDimens.fontNumeric,
        fontWeight: FontWeight.w700,
        color: palette.textPrimary,
        fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
      );

  @override
  Widget build(BuildContext context) {
    final changeColor = context.palette.forChange(quote.change);
    final textTheme = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        FlashPriceText(
          price: quote.lastTradedPrice,
          direction: quote.direction,
          style: _numericStyle(context.palette),
        ),
        Text(
          '${quote.change.format(withSign: true)}  '
          '${Money.formatBasisPoints(quote.changeBasisPoints)}',
          style: textTheme.bodySmall?.copyWith(
            color: changeColor,
            fontWeight: FontWeight.w600,
            fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
