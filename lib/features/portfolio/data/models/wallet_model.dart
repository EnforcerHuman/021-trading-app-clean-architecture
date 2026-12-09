import '../../../../core/entities/money.dart';
import '../../domain/entities/wallet.dart';

/// Data layer representation of a [Wallet].
class WalletModel {
  /// Creates a model from a balance in paise.
  const WalletModel({required this.balancePaise});

  /// Builds a model from a domain [Wallet].
  factory WalletModel.fromEntity(Wallet entity) => WalletModel(balancePaise: entity.balance.paise);

  /// Reads a model from its stored JSON form.
  factory WalletModel.fromJson(Map<String, dynamic> json) =>
      WalletModel(balancePaise: json['balancePaise'] as int);

  /// Cash balance in paise.
  final int balancePaise;

  /// The JSON form written to disk.
  Map<String, dynamic> toJson() => <String, dynamic>{'balancePaise': balancePaise};

  /// Converts to the domain entity.
  Wallet toEntity() => Wallet(balance: Money.fromPaise(balancePaise));
}
