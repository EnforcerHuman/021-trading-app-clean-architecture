import '../../../../core/entities/money.dart';
import '../../../../core/entities/price_direction.dart';
import '../../domain/entities/quote.dart';

/// Data layer representation of a [Quote].
///
/// Prices stay as integer paise and the direction as -1, 0 or 1 while in the
/// data layer; [toEntity] turns them into the domain value objects.
class QuoteModel {
  /// Creates a quote model.
  const QuoteModel({
    required this.symbol,
    required this.ltpPaise,
    required this.previousClosePaise,
    required this.direction,
  });

  /// Builds a model from a domain [Quote].
  factory QuoteModel.fromEntity(Quote entity) => QuoteModel(
        symbol: entity.symbol,
        ltpPaise: entity.lastTradedPrice.paise,
        previousClosePaise: entity.previousClose.paise,
        direction: switch (entity.direction) {
          PriceDirection.up => 1,
          PriceDirection.down => -1,
          PriceDirection.flat => 0,
        },
      );

  /// Symbol the quote belongs to.
  final String symbol;

  /// Last traded price in paise.
  final int ltpPaise;

  /// Previous close in paise.
  final int previousClosePaise;

  /// Direction of the last move: 1 up, -1 down, 0 unchanged.
  final int direction;

  /// Converts to the domain entity.
  Quote toEntity() => Quote(
        symbol: symbol,
        lastTradedPrice: Money.fromPaise(ltpPaise),
        previousClose: Money.fromPaise(previousClosePaise),
        direction: switch (direction) {
          > 0 => PriceDirection.up,
          < 0 => PriceDirection.down,
          _ => PriceDirection.flat,
        },
      );
}
