import '../../../../core/entities/money.dart';
import '../../domain/entities/trade_order.dart';

/// Data layer representation of a [TradeOrder].
class OrderModel {
  /// Creates a model.
  const OrderModel({
    required this.id,
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.pricePaise,
    required this.executedAtIso,
  });

  /// Builds a model from a domain [TradeOrder].
  factory OrderModel.fromEntity(TradeOrder entity) => OrderModel(
        id: entity.id,
        symbol: entity.symbol,
        side: entity.side.name,
        quantity: entity.quantity,
        pricePaise: entity.price.paise,
        executedAtIso: entity.executedAt.toIso8601String(),
      );

  /// Reads a model from its stored JSON form.
  factory OrderModel.fromJson(Map<String, dynamic> json) => OrderModel(
        id: json['id'] as String,
        symbol: json['symbol'] as String,
        side: json['side'] as String,
        quantity: json['quantity'] as int,
        pricePaise: json['pricePaise'] as int,
        executedAtIso: json['executedAt'] as String,
      );

  /// Order id.
  final String id;

  /// Symbol traded.
  final String symbol;

  /// `buy` or `sell`.
  final String side;

  /// Shares traded.
  final int quantity;

  /// Execution price in paise.
  final int pricePaise;

  /// Execution time as an ISO 8601 string.
  final String executedAtIso;

  /// The JSON form written to disk.
  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'symbol': symbol,
        'side': side,
        'quantity': quantity,
        'pricePaise': pricePaise,
        'executedAt': executedAtIso,
      };

  /// Converts to the domain entity.
  TradeOrder toEntity() => TradeOrder(
        id: id,
        symbol: symbol,
        side: OrderSide.values.byName(side),
        quantity: quantity,
        price: Money.fromPaise(pricePaise),
        executedAt: DateTime.parse(executedAtIso),
      );
}
