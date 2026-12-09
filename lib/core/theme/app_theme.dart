import 'package:flutter/material.dart';

import '../constants/app_dimens.dart';
import 'app_colors.dart';

/// The single theme the app runs with.
///
/// Type sizes and colours are declared once here, so widgets can use
/// `Theme.of(context).textTheme` and the colour scheme instead of inline values.
abstract final class AppTheme {
  /// Material 3 light theme built from [AppColors.seed].
  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(seedColor: AppColors.seed);
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      textTheme: _textTheme,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: colorScheme.surface,
        surfaceTintColor: colorScheme.surfaceTint,
        titleTextStyle: _textTheme.titleLarge?.copyWith(color: colorScheme.onSurface),
      ),
      dividerTheme: const DividerThemeData(
        space: AppDimens.dividerThickness,
        thickness: AppDimens.dividerThickness,
      ),
      navigationBarTheme: const NavigationBarThemeData(
        labelTextStyle: WidgetStatePropertyAll<TextStyle?>(_labelSmall),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
        isDense: true,
      ),
    );
  }

  static const TextStyle _labelSmall = TextStyle(
    fontSize: AppDimens.fontCaption,
    letterSpacing: 0.2,
  );

  static const TextTheme _textTheme = TextTheme(
    titleLarge: TextStyle(fontSize: AppDimens.fontHeadline, fontWeight: FontWeight.w700),
    titleMedium: TextStyle(fontSize: AppDimens.fontTitle, fontWeight: FontWeight.w600),
    bodyMedium: TextStyle(fontSize: AppDimens.fontBody),
    bodySmall: TextStyle(fontSize: AppDimens.fontCaption),
    labelSmall: _labelSmall,
    labelMedium: TextStyle(fontSize: AppDimens.fontBody, fontWeight: FontWeight.w600),
  );
}
