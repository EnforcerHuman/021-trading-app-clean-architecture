import 'package:flutter/material.dart';

import '../../../../../core/constants/app_dimens.dart';
import '../../../../../core/theme/app_palette.dart';
import '../../../../../core/utils/app_responsive.dart';

/// One label above one value, laid out three to a row.
class DetailStatGrid extends StatelessWidget {
  /// Creates the grid from label/value pairs, in reading order.
  const DetailStatGrid({required this.stats, super.key});

  /// Label and value pairs.
  final List<(String, String)> stats;

  @override
  Widget build(BuildContext context) {
    final responsive = AppResponsive.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Column(
      children: <Widget>[
        for (var start = 0; start < stats.length; start += 3)
          Padding(
            padding: EdgeInsets.only(bottom: responsive.width(AppDimens.spaceLg)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                for (var offset = 0; offset < 3; offset++)
                  Expanded(
                    child: start + offset < stats.length
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                stats[start + offset].$1,
                                style: textTheme.bodySmall
                                    ?.copyWith(color: context.palette.textSecondary),
                              ),
                              Text(
                                stats[start + offset].$2,
                                style: textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  fontFeatures: const <FontFeature>[
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          )
                        : const SizedBox.shrink(),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
