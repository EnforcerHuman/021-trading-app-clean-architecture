import 'package:flutter/material.dart';

import '../constants/app_dimens.dart';
import 'app_palette.dart';

/// The app's two themes.
///
/// Type sizes, colours, radii and component shapes are declared once here, so a
/// widget can use `Theme.of(context)` instead of inline values and a restyle
/// stays a change in one file. Both themes are built from an [AppPalette], which
/// is also handed to the tree as a [ThemeExtension] so widgets can read named
/// colours instead of guessing at the colour scheme.
abstract final class AppTheme {
  /// Material 3 light theme.
  static ThemeData get light => _build(AppPalette.light, Brightness.light);

  /// Material 3 dark theme.
  static ThemeData get dark => _build(AppPalette.dark, Brightness.dark);

  static ThemeData _build(AppPalette palette, Brightness brightness) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: palette.seed,
      brightness: brightness,
    ).copyWith(
      primary: palette.brand,
      onPrimary: palette.surface,
      secondary: palette.brand,
      onSecondary: palette.surface,
      surface: palette.surface,
      onSurface: palette.textPrimary,
      onSurfaceVariant: palette.textSecondary,
      surfaceContainerHighest: palette.surfaceMuted,
      surfaceContainerHigh: palette.surfaceMuted,
      surfaceContainerLow: palette.surfaceMuted,
      outlineVariant: palette.divider,
      outline: palette.divider,
      error: palette.loss,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      textTheme: _textThemeFor(palette),
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        foregroundColor: colorScheme.onSurface,
        titleTextStyle: _textThemeFor(palette).titleLarge?.copyWith(color: colorScheme.onSurface),
      ),
      dividerTheme: DividerThemeData(
        color: palette.divider,
        space: AppDimens.dividerThickness,
        thickness: AppDimens.dividerThickness,
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: AppDimens.navBarHeight,
        elevation: 0,
        backgroundColor: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: palette.brandTint,
        indicatorShape: StadiumBorder(),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>(
          (Set<WidgetState> states) => _labelSmall.copyWith(
            color: states.contains(WidgetState.selected)
                ? palette.brand
                : palette.textSecondary,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w600
                : FontWeight.w500,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith<IconThemeData?>(
          (Set<WidgetState> states) => IconThemeData(
            size: AppDimens.iconMd,
            color: states.contains(WidgetState.selected)
                ? palette.brand
                : palette.textSecondary,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: Size.fromHeight(AppDimens.buttonHeight),
          backgroundColor: palette.brand,
          foregroundColor: palette.surface,
          disabledBackgroundColor: palette.surfaceMuted,
          disabledForegroundColor: palette.textSecondary,
          textStyle: _textThemeFor(palette).labelMedium?.copyWith(fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimens.radiusPill),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: palette.brand,
          side: BorderSide(color: palette.divider),
          textStyle: _textThemeFor(palette).labelMedium?.copyWith(fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimens.radiusPill),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: palette.brand,
          textStyle: _textThemeFor(palette).labelMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.surfaceMuted,
        isDense: true,
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppDimens.spaceMd,
          vertical: AppDimens.spaceMd,
        ),
        hintStyle: _textThemeFor(palette).bodyMedium?.copyWith(color: palette.textSecondary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          borderSide: BorderSide(color: palette.brand, width: AppDimens.borderThin),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          borderSide: BorderSide(color: palette.loss, width: AppDimens.borderThin),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          borderSide: BorderSide(color: palette.loss, width: AppDimens.borderThin),
        ),
      ),
      cardTheme: CardThemeData(
        color: colorScheme.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          side: BorderSide(color: palette.divider),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: palette.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppDimens.radiusLg)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusLg),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: palette.textPrimary,
        contentTextStyle: _textThemeFor(palette).bodyMedium?.copyWith(color: palette.surface),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: palette.brand,
        inactiveTrackColor: palette.divider,
        thumbColor: palette.brand,
        overlayColor: palette.brandTint,
        trackHeight: AppDimens.borderThin * 4,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: palette.textSecondary,
        textColor: palette.textPrimary,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: palette.brand),
      extensions: <ThemeExtension<dynamic>>[palette],
    );
  }

  static final TextStyle _labelSmall = TextStyle(
    fontSize: AppDimens.fontCaption,
    letterSpacing: 0.2,
  );

  static TextTheme _textThemeFor(AppPalette p) => TextTheme(
    titleLarge: TextStyle(
      fontSize: AppDimens.fontHeadline,
      fontWeight: FontWeight.w700,
      color: p.textPrimary,
    ),
    titleMedium: TextStyle(
      fontSize: AppDimens.fontTitle,
      fontWeight: FontWeight.w600,
      color: p.textPrimary,
    ),
    bodyMedium: TextStyle(fontSize: AppDimens.fontBody, color: p.textPrimary),
    bodySmall: TextStyle(fontSize: AppDimens.fontCaption + 1, color: p.textSecondary),
    labelSmall: _labelSmall,
    labelMedium: TextStyle(
      fontSize: AppDimens.fontNumeric,
      fontWeight: FontWeight.w600,
      color: p.textPrimary,
    ),
  );
}
