/// The ranges the stock detail chart offers.
enum ChartRange {
  /// One trading session, one candle per five minutes.
  oneDay('1D', 75, 5),

  /// One week, one candle per hour.
  oneWeek('1W', 35, 60),

  /// One month, one candle per session.
  oneMonth('1M', 22, 1440),

  /// Three months, one candle per session.
  threeMonths('3M', 64, 1440),

  /// Six months, one candle per session.
  sixMonths('6M', 128, 1440),

  /// One year, one candle per week.
  oneYear('1Y', 52, 10080),

  /// Five years, one candle per week.
  fiveYears('5Y', 260, 10080),

  /// Everything the feed keeps, one candle per month.
  all('All', 120, 43200);

  const ChartRange(this.label, this.candleCount, this.minutesPerCandle);

  /// Text on the range chip.
  final String label;

  /// How many candles the series draws.
  final int candleCount;

  /// Minutes of trading each candle covers.
  final int minutesPerCandle;

  /// Whether the range is a single session, which the live feed extends.
  bool get isIntraday => this == ChartRange.oneDay;
}

/// How the price series is drawn.
enum ChartType {
  /// A line through the closes.
  line('Line'),

  /// Open, high, low, close candles.
  candle('Candles'),

  /// Open, high, low, close bars.
  bar('Bars');

  const ChartType(this.label);

  /// Text shown in the chart type menu.
  final String label;
}
