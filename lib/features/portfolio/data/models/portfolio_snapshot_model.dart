import 'holding_model.dart';
import 'order_model.dart';
import 'wallet_model.dart';

/// Everything the portfolio persists, as one document.
///
/// Keeping the wallet, holdings and orders in a single stored document means a
/// trade is written atomically: a restart can never show a wallet that paid for
/// shares the holdings list does not have.
class PortfolioSnapshotModel {
  /// Creates a snapshot.
  const PortfolioSnapshotModel({
    required this.wallet,
    required this.holdings,
    required this.orders,
  });

  /// Reads a snapshot from its stored JSON form.
  factory PortfolioSnapshotModel.fromJson(Map<String, dynamic> json) => PortfolioSnapshotModel(
        wallet: WalletModel.fromJson(json['wallet'] as Map<String, dynamic>),
        holdings: (json['holdings'] as List<dynamic>)
            .map((dynamic item) => HoldingModel.fromJson(item as Map<String, dynamic>))
            .toList(growable: false),
        orders: (json['orders'] as List<dynamic>)
            .map((dynamic item) => OrderModel.fromJson(item as Map<String, dynamic>))
            .toList(growable: false),
      );

  /// Cash balance.
  final WalletModel wallet;

  /// Shares held.
  final List<HoldingModel> holdings;

  /// Filled orders, newest first.
  final List<OrderModel> orders;

  /// The JSON form written to disk.
  Map<String, dynamic> toJson() => <String, dynamic>{
        'wallet': wallet.toJson(),
        'holdings': holdings.map((HoldingModel model) => model.toJson()).toList(growable: false),
        'orders': orders.map((OrderModel model) => model.toJson()).toList(growable: false),
      };
}
