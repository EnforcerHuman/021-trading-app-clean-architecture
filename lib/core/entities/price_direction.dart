/// Direction of the most recent price move for a symbol.
enum PriceDirection {
  /// The price moved up on the last tick.
  up,

  /// The price moved down on the last tick.
  down,

  /// The price did not move on the last tick.
  flat,
}
