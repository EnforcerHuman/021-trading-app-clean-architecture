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

  /// Fully rounded corners, used by pills, chips and primary buttons.
  static const double radiusPill = 100;

  /// Font size for captions and secondary labels.
  static const double fontCaption = 11;

  /// Font size for body text.
  static const double fontBody = 14;

  /// Font size for emphasised numbers.
  static const double fontNumeric = 15;

  /// Font size for section titles.
  static const double fontTitle = 17;

  /// Font size for page titles.
  static const double fontHeadline = 22;

  /// Font size for the large aggregate P&L figure.
  static const double fontDisplay = 24;

  /// Height of a dense data row.
  static const double rowHeight = 68;

  /// Height of the bottom tab bar.
  static const double navBarHeight = 66;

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

  /// Diameter of the avatar on the profile screen.
  static const double profileAvatarSize = 56;

  /// Height of the candlestick chart on the stock detail screen.
  static const double detailChartHeight = 200;

  /// How many ticks the stock detail chart keeps.
  static const int detailTickWindow = 240;

  /// Scroll distance after which the stock detail header collapses.
  static const double detailCollapseOffset = 40;

  /// Thickness of the low-to-high range track in the performance block.
  static const double rangeTrackHeight = 4;

  /// Width of the marker that sits on the range track.
  static const double rangeMarkerSize = 12;

  /// Minimum height of a tappable primary action.
  static const double buttonHeight = 48;

  /// Height of the tick rate slider.
  static const double sliderHeight = 40;

  /// Maximum number of lines a stock name may occupy in a row.
  static const int maxNameLines = 1;

  /// Share of the screen height a picker sheet may cover.
  static const double pickerHeightFactor = 0.6;

  /// Width of the sparkline drawn inside a quote row.
  static const double sparkWidth = 46;

  /// Height of the sparkline drawn inside a quote row.
  static const double sparkHeight = 26;

  /// How many recent prices the sparkline keeps.
  static const int sparkPoints = 40;

  /// Opacity of a hairline border drawn around a card.
  static const double cardBorderOpacity = 1;

  /// Vertical padding inside a summary card.
  static const double cardPadding = 16;

  /// Height of the quantity stepper on the trade ticket.
  static const double stepperHeight = 48;

  /// Height of the price chart on the trade ticket.
  static const double chartHeight = 72;

  /// How many ticks the ticket chart keeps.
  static const int chartPoints = 60;

  /// Opacity of the fill under a chart line.
  static const double chartFillOpacity = 0.14;
}
