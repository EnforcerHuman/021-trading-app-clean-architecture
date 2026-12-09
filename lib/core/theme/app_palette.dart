import 'package:flutter/material.dart';

import '../entities/money.dart';

/// Every colour the app draws with, in one place, for one brightness.
///
/// A palette is handed to the widget tree as a [ThemeExtension], so a widget
/// reads `context.palette.gain` instead of a fixed colour and the same widget
/// works in light and in dark. Adding a colour means adding a field here and in
/// both palettes; nothing else can drift.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  /// Creates a palette.
  const AppPalette({
    required this.brand,
    required this.seed,
    required this.surface,
    required this.surfaceMuted,
    required this.divider,
    required this.textPrimary,
    required this.textSecondary,
    required this.gain,
    required this.loss,
    required this.flat,
    required this.gainTint,
    required this.lossTint,
    required this.brandTint,
    required this.gainFlash,
    required this.lossFlash,
    required this.onBrand,
    required this.shadow,
  });

  /// Brand colour, used for the primary action and the selected tab.
  final Color brand;

  /// Seed colour the Material colour scheme is generated from.
  final Color seed;

  /// Page background.
  final Color surface;

  /// Background behind cards, inputs and summary strips.
  final Color surfaceMuted;

  /// Hairline colour for separators and card borders.
  final Color divider;

  /// Titles and prices.
  final Color textPrimary;

  /// Company names, timestamps and other secondary labels.
  final Color textSecondary;

  /// Text and icon colour for a gain.
  final Color gain;

  /// Text and icon colour for a loss.
  final Color loss;

  /// Text colour for an unchanged value.
  final Color flat;

  /// Background tint behind a gain.
  final Color gainTint;

  /// Background tint behind a loss.
  final Color lossTint;

  /// Background tint behind the brand.
  final Color brandTint;

  /// Flash colour behind a price that just moved up.
  final Color gainFlash;

  /// Flash colour behind a price that just moved down.
  final Color lossFlash;

  /// Text and icon colour drawn on top of [brand].
  final Color onBrand;

  /// Shadow colour for raised surfaces.
  final Color shadow;

  /// The light palette: white pages, near-black text, vivid green brand.
  static const AppPalette light = AppPalette(
    brand: Color(0xFF00B386),
    seed: Color(0xFF00B386),
    surface: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFF5F6F8),
    divider: Color(0xFFEBECF0),
    textPrimary: Color(0xFF2D2F39),
    textSecondary: Color(0xFF7C7E8C),
    gain: Color(0xFF00A15A),
    loss: Color(0xFFE05A3D),
    flat: Color(0xFF7C7E8C),
    gainTint: Color(0x1400A15A),
    lossTint: Color(0x14E05A3D),
    brandTint: Color(0x1400B386),
    gainFlash: Color(0x1F00A15A),
    lossFlash: Color(0x1FE05A3D),
    onBrand: Color(0xFFFFFFFF),
    shadow: Color(0x14000000),
  );

  /// The dark palette: near-black pages, off-white text, brighter green.
  static const AppPalette dark = AppPalette(
    brand: Color(0xFF00D09C),
    seed: Color(0xFF00D09C),
    surface: Color(0xFF0E1116),
    surfaceMuted: Color(0xFF181C23),
    divider: Color(0xFF262B33),
    textPrimary: Color(0xFFF3F4F6),
    textSecondary: Color(0xFF9AA1AC),
    gain: Color(0xFF00D09C),
    loss: Color(0xFFFF6B5E),
    flat: Color(0xFF9AA1AC),
    gainTint: Color(0x1F00D09C),
    lossTint: Color(0x1FFF6B5E),
    brandTint: Color(0x1F00D09C),
    gainFlash: Color(0x3300D09C),
    lossFlash: Color(0x33FF6B5E),
    onBrand: Color(0xFF06251C),
    shadow: Color(0x66000000),
  );

  /// The colour an amount should be drawn in: green for a gain, red for a loss
  /// and grey when nothing moved.
  Color forChange(Money change) {
    if (change.isPositive) return gain;
    if (change.isNegative) return loss;
    return flat;
  }

  @override
  AppPalette copyWith({
    Color? brand,
    Color? seed,
    Color? surface,
    Color? surfaceMuted,
    Color? divider,
    Color? textPrimary,
    Color? textSecondary,
    Color? gain,
    Color? loss,
    Color? flat,
    Color? gainTint,
    Color? lossTint,
    Color? brandTint,
    Color? gainFlash,
    Color? lossFlash,
    Color? onBrand,
    Color? shadow,
  }) =>
      AppPalette(
        brand: brand ?? this.brand,
        seed: seed ?? this.seed,
        surface: surface ?? this.surface,
        surfaceMuted: surfaceMuted ?? this.surfaceMuted,
        divider: divider ?? this.divider,
        textPrimary: textPrimary ?? this.textPrimary,
        textSecondary: textSecondary ?? this.textSecondary,
        gain: gain ?? this.gain,
        loss: loss ?? this.loss,
        flat: flat ?? this.flat,
        gainTint: gainTint ?? this.gainTint,
        lossTint: lossTint ?? this.lossTint,
        brandTint: brandTint ?? this.brandTint,
        gainFlash: gainFlash ?? this.gainFlash,
        lossFlash: lossFlash ?? this.lossFlash,
        onBrand: onBrand ?? this.onBrand,
        shadow: shadow ?? this.shadow,
      );

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      brand: Color.lerp(brand, other.brand, t)!,
      seed: Color.lerp(seed, other.seed, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      gain: Color.lerp(gain, other.gain, t)!,
      loss: Color.lerp(loss, other.loss, t)!,
      flat: Color.lerp(flat, other.flat, t)!,
      gainTint: Color.lerp(gainTint, other.gainTint, t)!,
      lossTint: Color.lerp(lossTint, other.lossTint, t)!,
      brandTint: Color.lerp(brandTint, other.brandTint, t)!,
      gainFlash: Color.lerp(gainFlash, other.gainFlash, t)!,
      lossFlash: Color.lerp(lossFlash, other.lossFlash, t)!,
      onBrand: Color.lerp(onBrand, other.onBrand, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
    );
  }
}

/// Reads the palette the current theme carries.
extension AppPaletteContext on BuildContext {
  /// Colours for the active brightness.
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
}
