import 'package:equatable/equatable.dart';

import '../../../../core/entities/money.dart';

/// The simulated cash balance orders are settled against.
class Wallet extends Equatable {
  /// Creates a wallet holding [balance].
  const Wallet({required this.balance});

  /// Cash available to buy with.
  final Money balance;

  /// Whether [amount] can be spent from this wallet.
  bool canAfford(Money amount) => balance.isAtLeast(amount);

  @override
  List<Object?> get props => <Object?>[balance];
}
