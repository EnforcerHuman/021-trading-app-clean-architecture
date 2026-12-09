import '../../../../core/entities/money.dart';
import '../../domain/entities/stock.dart';

/// Data layer representation of a [Stock].
///
/// The stock universe is a compile time constant in this app, so the model only
/// has to convert between the layer's integer paise and the domain's [Money].
class StockModel {
  /// Creates a stock model.
  const StockModel({
    required this.symbol,
    required this.name,
    required this.previousClosePaise,
  });

  /// Builds a model from a domain [Stock].
  factory StockModel.fromEntity(Stock entity) => StockModel(
        symbol: entity.symbol,
        name: entity.name,
        previousClosePaise: entity.previousClose.paise,
      );

  /// Exchange symbol.
  final String symbol;

  /// Display name of the company.
  final String name;

  /// Previous close in paise.
  final int previousClosePaise;

  /// Converts to the domain entity.
  Stock toEntity() => Stock(
        symbol: symbol,
        name: name,
        previousClose: Money.fromPaise(previousClosePaise),
      );
}
