import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/app_responsive.dart';

/// A plain, honest screen for a profile row the app has no feature behind.
///
/// It says what the feature would do and why this build does not do it, instead
/// of leaving the row as a dead tap.
class ProfileInfoPage extends StatelessWidget {
  /// Creates the page for one [slug] from [content].
  const ProfileInfoPage({required this.slug, super.key});

  /// Which info page to show.
  final String slug;

  /// Title and body for each slug.
  static const Map<String, (String, String)> content = <String, (String, String)>{
    'details': (AppStrings.profileDetailsTitle, AppStrings.profileDetailsBody),
    'bank': (AppStrings.bankTitle, AppStrings.bankBody),
    'reports': (AppStrings.reportsTitle, AppStrings.reportsBody),
    'help': (AppStrings.helpTitle, AppStrings.helpBody),
    'about': (AppStrings.aboutTitle, AppStrings.aboutBody),
  };

  @override
  Widget build(BuildContext context) {
    final responsive = AppResponsive.of(context);
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final entry = content[slug] ??
        (AppStrings.aboutTitle, AppStrings.aboutBody);
    return Scaffold(
      backgroundColor: palette.surface,
      appBar: AppBar(
        title: Text(entry.$1),
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back, size: AppDimens.iconMd),
        ),
      ),
      body: Padding(
        padding: responsive.all(AppDimens.spaceLg),
        child: Text(
          entry.$2,
          style: textTheme.bodyMedium?.copyWith(color: palette.textSecondary, height: 1.5),
        ),
      ),
    );
  }
}
