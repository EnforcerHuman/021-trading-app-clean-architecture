import 'package:flutter/material.dart';

import '../../../../../core/constants/app_dimens.dart';
import '../../../../../core/entities/money.dart';
import '../../../../../core/theme/app_palette.dart';
import '../../../../../core/utils/app_responsive.dart';
import '../../../domain/entities/candle.dart';

/// The content behind the Technicals, News and Events tabs.
///
/// All of it is derived from the demo price series and is labelled as demo data,
/// so nothing here reads as real market news or real research.
class DetailTabContent extends StatelessWidget {
  /// Creates the content for [tab] (1 = technicals, 2 = news, 3 = events).
  const DetailTabContent({
    required this.tab,
    required this.symbol,
    required this.candles,
    required this.lastPrice,
    super.key,
  });

  /// Which tab is showing.
  final int tab;

  /// Symbol the page is about.
  final String symbol;

  /// The series the chart is drawing.
  final List<Candle> candles;

  /// Latest price.
  final Money lastPrice;

  @override
  Widget build(BuildContext context) {
    final responsive = AppResponsive.of(context);
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    if (tab == 1) {
      final closes = candles.map((Candle c) => c.close).toList();
      final fast = _average(closes, 5);
      final slow = _average(closes, 20);
      final high = candles.isEmpty
          ? 0
          : candles.map((Candle c) => c.high).reduce((int a, int b) => a > b ? a : b);
      final low = candles.isEmpty
          ? 0
          : candles.map((Candle c) => c.low).reduce((int a, int b) => a < b ? a : b);
      final position = high == low ? 0.5 : (lastPrice.paise - low) / (high - low);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _DemoChip(palette: palette),
          SizedBox(height: responsive.height(AppDimens.spaceMd)),
          _StatRow(label: '5 candle average', value: Money.fromPaise(fast).format()),
          _StatRow(label: '20 candle average', value: Money.fromPaise(slow).format()),
          _StatRow(
            label: 'Trend',
            value: lastPrice.paise >= slow
                ? 'Above the 20 candle average'
                : 'Below the 20 candle average',
          ),
          _StatRow(
            label: 'Position in range',
            value: '${(position * 100).clamp(0, 100).round()}% of the selected range',
          ),
          SizedBox(height: responsive.height(AppDimens.spaceSm)),
          Text(
            'Computed from the demo price series, not from an indicator service.',
            style: textTheme.bodySmall?.copyWith(color: palette.textSecondary),
          ),
        ],
      );
    }

    if (tab == 2) {
      final closes = candles.map((Candle c) => c.close).toList();
      final trend = lastPrice.paise >= _average(closes, 20) ? 'holds above' : 'trades below';
      final headlines = <String>[
        'Demo wire: $symbol $trend its 20 candle average on the selected range',
        'Demo wire: $symbol ends the session near ${lastPrice.format()}',
        'Demo wire: volume in $symbol tracks the bars on the chart',
      ];
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _DemoChip(palette: palette),
          SizedBox(height: responsive.height(AppDimens.spaceMd)),
          for (final headline in headlines)
            Padding(
              padding: EdgeInsets.only(bottom: responsive.height(AppDimens.spaceMd)),
              child: Text(
                headline,
                style: textTheme.bodyMedium?.copyWith(color: palette.textPrimary),
              ),
            ),
          Text(
            'These headlines are generated from the demo series. No real news feed is connected.',
            style: textTheme.bodySmall?.copyWith(color: palette.textSecondary),
          ),
        ],
      );
    }

    if (tab == 3) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _DemoChip(palette: palette),
          SizedBox(height: responsive.height(AppDimens.spaceMd)),
          const _StatRow(label: 'Quarterly results (estimated)', value: 'Demo calendar'),
          const _StatRow(label: 'Dividend record date (estimated)', value: 'Demo calendar'),
          const _StatRow(label: 'Annual general meeting (estimated)', value: 'Demo calendar'),
          SizedBox(height: responsive.height(AppDimens.spaceSm)),
          Text(
            'The demo feed carries no corporate calendar, so these are placeholders rather than dates.',
            style: textTheme.bodySmall?.copyWith(color: palette.textSecondary),
          ),
        ],
      );
    }

    return const SizedBox.shrink();
  }

  static int _average(List<int> values, int window) {
    if (values.isEmpty) return 0;
    final slice = values.length <= window ? values : values.sublist(values.length - window);
    final total = slice.fold<int>(0, (int a, int b) => a + b);
    return (total / slice.length).round();
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimens.spaceMd),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Text(label, style: textTheme.bodySmall?.copyWith(color: palette.textSecondary)),
          ),
          const SizedBox(width: AppDimens.spaceMd),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: textTheme.bodyMedium?.copyWith(color: palette.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

/// The little chip that marks synthetic content as demo data.
class _DemoChip extends StatelessWidget {
  const _DemoChip({required this.palette});

  final AppPalette palette;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimens.spaceSm,
          vertical: AppDimens.spaceXxs,
        ),
        decoration: BoxDecoration(
          color: palette.brandTint,
          borderRadius: BorderRadius.circular(AppDimens.radiusSm),
        ),
        child: Text(
          'Demo data',
          style: Theme.of(context)
              .textTheme
              .labelSmall
              ?.copyWith(color: palette.brand, fontWeight: FontWeight.w600),
        ),
      );
}
