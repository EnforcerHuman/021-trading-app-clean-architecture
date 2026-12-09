import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/usecases/usecase.dart';
import '../entities/quote.dart';
import '../repositories/market_repository.dart';

/// Parameters for [WatchQuote].
class WatchQuoteParams extends Equatable {
  /// Creates the parameters.
  const WatchQuoteParams({required this.symbol});

  /// Symbol to follow.
  final String symbol;

  @override
  List<Object?> get props => <Object?>[symbol];
}

/// Follows the live quote of one symbol.
@injectable
class WatchQuote implements StreamUseCase<Quote, WatchQuoteParams> {
  /// Creates the use case.
  const WatchQuote(this._repository);

  final MarketRepository _repository;

  @override
  Stream<Quote> call(WatchQuoteParams params) => _repository.watchQuote(params.symbol);
}
