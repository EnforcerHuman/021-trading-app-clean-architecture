/// Design tokens for spacing, radii, type sizes and row metrics.
///
/// Widgets never hardcode layout numbers; they take them from here and scale
/// them with `AppResponsive` so the same layout works on small phones and
/// tablets.
abstract final class AppDimens {
  /// Width the layout was designed against, in logical pixels.
  static const double designWidth = 400;

  /// Lower bound applied when scaling design values down.
  static const double minScale = 0.85;

  /// Upper bound applied when scaling design values up.
  static const double maxScale = 1.6;

  /// Tiniest spacing unit, used for the padding inside a price cell.
  static const double spaceXxs = 2;

  /// Smallest spacing unit, used for gaps between tightly related labels.
  static const double spaceXs = 4;

  /// Small spacing, used inside compact rows.
  static const double spaceSm = 8;

  /// Medium spacing, the default padding inside cards and rows.
  static const double spaceMd = 12;

  /// Large spacing, used between sections.
  static const double spaceLg = 16;

  /// Extra large spacing, used for empty states and page headers.
  static const double spaceXl = 24;

  /// Corner radius for small surfaces such as chips.
  static const double radiusSm = 8;

  /// Corner radius for cards.
  static const double radiusMd = 12;

  /// Corner radius for sheets and dialogs.
  static const double radiusLg = 20;

  /// Font size for captions and secondary labels.
  static const double fontCaption = 11;

  /// Font size for body text.
  static const double fontBody = 13;

  /// Font size for emphasised numbers.
  static const double fontNumeric = 14;

  /// Font size for section titles.
  static const double fontTitle = 16;

  /// Font size for page titles.
  static const double fontHeadline = 20;

  /// Font size for the large aggregate P&L figure.
  static const double fontDisplay = 24;

  /// Height of a dense data row.
  static const double rowHeight = 60;

  /// Height of a list divider.
  static const double dividerThickness = 1;

  /// Size of the small icons used inside rows.
  static const double iconSm = 16;

  /// Size of standard icons.
  static const double iconMd = 20;

  /// Thickness of a selection indicator or border.
  static const double borderThin = 1;

  /// How long the colour flash behind a changed price stays visible.
  static const int flashDurationMs = 450;

  /// How long the flash takes to fade back to transparent.
  static const int flashFadeMs = 120;

  /// Minimum height of a tappable primary action.
  static const double buttonHeight = 48;

  /// Height of the tick rate slider.
  static const double sliderHeight = 40;

  /// Maximum number of lines a stock name may occupy in a row.
  static const int maxNameLines = 1;

  /// Share of the screen height a picker sheet may cover.
  static const double pickerHeightFactor = 0.6;
}
