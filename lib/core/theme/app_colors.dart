import 'package:flutter/material.dart';

import '../entities/money.dart';

/// Colour tokens for the app.
///
/// Widgets read colours from the theme or from here; they never hardcode a
/// `Color(...)` literal inline.
abstract final class AppColors {
  /// Seed colour the Material 3 colour scheme is generated from.
  static const Color seed = Color(0xFF3F51B5);

  /// Text and icon colour for a gain.
  static const Color gain = Color(0xFF1B7F3B);

  /// Text and icon colour for a loss.
  static const Color loss = Color(0xFFC62828);

  /// Text colour for an unchanged value.
  static const Color flat = Color(0xFF5F6368);

  /// Background tint flashed behind a price that just moved up.
  static const Color gainFlash = Color(0x1F1B7F3B);

  /// Background tint flashed behind a price that just moved down.
  static const Color lossFlash = Color(0x1FC62828);

  /// The colour an amount should be drawn in: green for a gain, red for a loss
  /// and grey when nothing moved.
  static Color forChange(Money change) {
    if (change.isPositive) return gain;
    if (change.isNegative) return loss;
    return flat;
  }
}
