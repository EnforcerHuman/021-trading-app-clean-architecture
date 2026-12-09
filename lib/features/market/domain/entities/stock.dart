import 'package:equatable/equatable.dart';

import '../../../../core/entities/money.dart';

/// A stock the mock feed carries.
class Stock extends Equatable {
  /// Creates a stock.
  const Stock({
    required this.symbol,
    required this.name,
    required this.previousClose,
  });

  /// Exchange symbol, for example `RELIANCE`.
  final String symbol;

  /// Display name of the company.
  final String name;

  /// Previous session's closing price, the base for change and change %.
  final Money previousClose;

  @override
  List<Object?> get props => <Object?>[symbol, name, previousClose];
}
