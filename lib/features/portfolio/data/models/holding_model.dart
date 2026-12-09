import '../../../../core/entities/money.dart';
import '../../domain/entities/holding.dart';

/// Data layer representation of a [Holding].
class HoldingModel {
  /// Creates a model.
  const HoldingModel({
    required this.symbol,
    required this.quantity,
    required this.investedPaise,
  });

  /// Builds a model from a domain [Holding].
  factory HoldingModel.fromEntity(Holding entity) => HoldingModel(
        symbol: entity.symbol,
        quantity: entity.quantity,
        investedPaise: entity.investedValue.paise,
      );

  /// Reads a model from its stored JSON form.
  factory HoldingModel.fromJson(Map<String, dynamic> json) => HoldingModel(
        symbol: json['symbol'] as String,
        quantity: json['quantity'] as int,
        investedPaise: json['investedPaise'] as int,
      );

  /// Symbol held.
  final String symbol;

  /// Shares held.
  final int quantity;

  /// Total amount invested, in paise.
  final int investedPaise;

  /// The JSON form written to disk.
  Map<String, dynamic> toJson() => <String, dynamic>{
        'symbol': symbol,
        'quantity': quantity,
        'investedPaise': investedPaise,
      };

  /// Converts to the domain entity.
  Holding toEntity() => Holding(
        symbol: symbol,
        quantity: quantity,
        investedValue: Money.fromPaise(investedPaise),
      );
}
