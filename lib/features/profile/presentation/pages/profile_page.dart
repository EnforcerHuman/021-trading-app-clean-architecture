import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../../core/utils/app_responsive.dart';
import 'widgets/profile_header.dart';
import 'widgets/profile_menu_group.dart';

/// The profile tab: who you are, the app's settings and the account menu.
///
/// Every row either opens a screen the app has, or opens an honest screen that
/// explains why this build does not have that feature yet.
class ProfilePage extends StatelessWidget {
  /// Creates the page.
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final responsive = AppResponsive.of(context);
    final palette = context.palette;
    final themeCubit = context.read<ThemeCubit>();
    return ListView(
      padding: responsive.all(AppDimens.spaceLg),
      children: <Widget>[
        const ProfileHeader(
          name: AppStrings.profileName,
          subtitle: AppStrings.profileSubtitle,
        ),
        SizedBox(height: responsive.height(AppDimens.spaceXl)),
        Text(
          AppStrings.appearanceLabel,
          style: Theme.of(context)
              .textTheme
              .bodySmall
              ?.copyWith(color: palette.textSecondary),
        ),
        SizedBox(height: responsive.height(AppDimens.spaceSm)),
        BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (BuildContext context, ThemeMode mode) => SegmentedButton<ThemeMode>(
            segments: const <ButtonSegment<ThemeMode>>[
              ButtonSegment<ThemeMode>(
                value: ThemeMode.system,
                label: Text(AppStrings.themeSystem),
              ),
              ButtonSegment<ThemeMode>(
                value: ThemeMode.light,
                label: Text(AppStrings.themeLight),
              ),
              ButtonSegment<ThemeMode>(
                value: ThemeMode.dark,
                label: Text(AppStrings.themeDark),
              ),
            ],
            selected: <ThemeMode>{mode},
            showSelectedIcon: false,
            onSelectionChanged: (Set<ThemeMode> selection) =>
                themeCubit.setMode(selection.first),
          ),
        ),
        SizedBox(height: responsive.height(AppDimens.spaceXl)),
        ProfileMenuGroup(
          items: <ProfileMenuItem>[
            (
              label: AppStrings.profileDetailsTitle,
              trailing: null,
              onTap: () => context.push(AppRoutes.profileInfo('details')),
            ),
            (
              label: AppStrings.bankTitle,
              trailing: null,
              onTap: () => context.push(AppRoutes.profileInfo('bank')),
            ),
            (
              label: AppStrings.reportsTitle,
              trailing: null,
              onTap: () => context.push(AppRoutes.profileInfo('reports')),
            ),
          ],
        ),
        SizedBox(height: responsive.height(AppDimens.spaceLg)),
        ProfileMenuGroup(
          items: <ProfileMenuItem>[
            (
              label: AppStrings.tabHoldings,
              trailing: null,
              onTap: () => context.go(AppRoutes.holdings),
            ),
            (
              label: AppStrings.tabOrders,
              trailing: null,
              onTap: () => context.go(AppRoutes.orders),
            ),
            (
              label: AppStrings.tabWatchlists,
              trailing: null,
              onTap: () => context.go(AppRoutes.watchlists),
            ),
            (
              label: AppStrings.tabMarket,
              trailing: null,
              onTap: () => context.go(AppRoutes.market),
            ),
          ],
        ),
        SizedBox(height: responsive.height(AppDimens.spaceLg)),
        ProfileMenuGroup(
          items: <ProfileMenuItem>[
            (
              label: AppStrings.helpTitle,
              trailing: null,
              onTap: () => context.push(AppRoutes.profileInfo('help')),
            ),
            (
              label: AppStrings.aboutTitle,
              trailing: null,
              onTap: () => context.push(AppRoutes.profileInfo('about')),
            ),
          ],
        ),
        SizedBox(height: responsive.height(AppDimens.spaceLg)),
        InkWell(
          onTap: () => _confirmSignOut(context),
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          child: Container(
            padding: responsive.padding(
              horizontal: AppDimens.spaceLg,
              vertical: AppDimens.spaceLg,
            ),
            decoration: BoxDecoration(
              color: palette.surfaceMuted,
              borderRadius: BorderRadius.circular(AppDimens.radiusMd),
            ),
            child: Text(
              AppStrings.signOutLabel,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: palette.loss, fontWeight: FontWeight.w600),
            ),
          ),
        ),
        SizedBox(height: responsive.height(AppDimens.spaceXl)),
      ],
    );
  }

  Future<void> _confirmSignOut(BuildContext context) async {
    final signedOut = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text(AppStrings.signOutTitle),
        content: const Text(AppStrings.signOutBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(AppStrings.signOutLabel),
          ),
        ],
      ),
    );
    if (signedOut != true || !context.mounted) return;
    context.go(AppRoutes.watchlists);
  }
}
