import 'package:dartz/dartz.dart' show Either, Left, Right;
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../../core/utils/clock.dart';
import '../../../../core/utils/either_extensions.dart';
import '../../../../core/utils/id_generator.dart';
import '../../../market/domain/repositories/market_repository.dart';
import '../entities/holding.dart';
import '../entities/trade_order.dart';
import '../repositories/portfolio_repository.dart';
import 'validate_order_quantity.dart';

/// Parameters for [PlaceOrder].
class PlaceOrderParams extends Equatable {
  /// Creates the parameters.
  const PlaceOrderParams({
    required this.symbol,
    required this.side,
    required this.quantityText,
  });

  /// Symbol to trade.
  final String symbol;

  /// Buy or sell.
  final OrderSide side;

  /// Raw text from the quantity field.
  final String quantityText;

  @override
  List<Object?> get props => <Object?>[symbol, side, quantityText];
}

/// Validates a ticket and fills it at the current price.
///
/// The order executes at the last traded price at the moment of submission, not
/// the price that was on screen when the ticket opened, so the wallet is never
/// charged a stale number.
@injectable
class PlaceOrder implements UseCase<TradeOrder, PlaceOrderParams> {
  /// Creates the use case.
  const PlaceOrder(
    this._validateQuantity,
    this._portfolioRepository,
    this._marketRepository,
    this._idGenerator,
    this._clock,
  );

  final ValidateOrderQuantity _validateQuantity;
  final PortfolioRepository _portfolioRepository;
  final MarketRepository _marketRepository;
  final IdGenerator _idGenerator;
  final Clock _clock;

  @override
  Future<Either<Failure, TradeOrder>> call(PlaceOrderParams params) async {
    final quantityResult = await _validateQuantity(
      ValidateOrderQuantityParams(quantityText: params.quantityText),
    );
    final quantityFailure = quantityResult.leftOrNull;
    if (quantityFailure != null) return Left(quantityFailure);
    final quantity = quantityResult.rightOrNull!;

    final priceResult = await _marketRepository.getLastTradedPrice(params.symbol);
    final priceFailure = priceResult.leftOrNull;
    if (priceFailure != null) return Left(priceFailure);
    final price = priceResult.rightOrNull!;

    final value = price.times(quantity);

    if (params.side == OrderSide.buy) {
      final walletResult = await _portfolioRepository.getWallet();
      final walletFailure = walletResult.leftOrNull;
      if (walletFailure != null) return Left(walletFailure);
      final wallet = walletResult.rightOrNull!;
      if (!wallet.canAfford(value)) {
        return Left(
          InsufficientBalanceFailure(requiredAmount: value, availableBalance: wallet.balance),
        );
      }
    } else {
      final holdingsResult = await _portfolioRepository.getHoldings();
      final holdingsFailure = holdingsResult.leftOrNull;
      if (holdingsFailure != null) return Left(holdingsFailure);
      final held = (holdingsResult.rightOrNull ?? const <Holding>[])
          .where((Holding holding) => holding.symbol == params.symbol)
          .fold<int>(0, (int total, Holding holding) => total + holding.quantity);
      if (quantity > held) {
        return Left(
          InsufficientHoldingsFailure(
            symbol: params.symbol,
            requestedQuantity: quantity,
            heldQuantity: held,
          ),
        );
      }
    }

    final order = TradeOrder(
      id: _idGenerator.next(),
      symbol: params.symbol,
      side: params.side,
      quantity: quantity,
      price: price,
      executedAt: _clock.now(),
    );

    final executed = await _portfolioRepository.executeOrder(order);
    final executeFailure = executed.leftOrNull;
    if (executeFailure != null) return Left(executeFailure);

    return Right(order);
  }
}
