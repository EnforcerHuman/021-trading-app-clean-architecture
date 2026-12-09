import 'package:flutter/material.dart';

import '../entities/money.dart';

/// Colour tokens for the app.
///
/// The palette follows the look of a modern Indian broking app: a vivid green
/// brand colour on white, near-black text, grey secondary labels and a soft
/// off-white surface for cards. Widgets read colours from the theme or from
/// here; they never hardcode a `Color(...)` literal inline.
abstract final class AppColors {
  /// Brand green, used for the primary action, the selected tab and gains.
  static const Color brand = Color(0xFF00B386);

  /// Seed colour the Material 3 colour scheme is generated from.
  static const Color seed = brand;

  /// Plain white page background.
  static const Color surface = Color(0xFFFFFFFF);

  /// Off-white used behind cards, inputs and the summary strips.
  static const Color surfaceMuted = Color(0xFFF5F6F8);

  /// Hairline colour for row separators and card borders.
  static const Color divider = Color(0xFFEBECF0);

  /// Near-black used for titles and prices.
  static const Color textPrimary = Color(0xFF2D2F39);

  /// Grey used for company names, timestamps and other secondary labels.
  static const Color textSecondary = Color(0xFF7C7E8C);

  /// Text and icon colour for a gain.
  static const Color gain = Color(0xFF00A15A);

  /// Text and icon colour for a loss.
  static const Color loss = Color(0xFFE05A3D);

  /// Text colour for an unchanged value.
  static const Color flat = textSecondary;

  /// Background tint behind a gain, used for chips and the buy side.
  static const Color gainTint = Color(0x1400A15A);

  /// Background tint behind a loss, used for chips and the sell side.
  static const Color lossTint = Color(0x14E05A3D);

  /// Background tint behind the brand, used for the selected tab and pills.
  static const Color brandTint = Color(0x1400B386);

  /// Background tint flashed behind a price that just moved up.
  static const Color gainFlash = Color(0x1F00A15A);

  /// Background tint flashed behind a price that just moved down.
  static const Color lossFlash = Color(0x1FE05A3D);

  /// The colour an amount should be drawn in: green for a gain, red for a loss
  /// and grey when nothing moved.
  static Color forChange(Money change) {
    if (change.isPositive) return gain;
    if (change.isNegative) return loss;
    return flat;
  }
}
