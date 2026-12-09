import 'dart:async';
import 'dart:math' as math;

import 'package:injectable/injectable.dart';

import '../../../../core/error/exceptions.dart';
import '../../domain/market_limits.dart';
import '../models/quote_model.dart';
import '../models/stock_model.dart';
import 'market_feed_data_source.dart';

/// The ten stocks every screen in the app uses.
const List<StockModel> _stockUniverse = <StockModel>[
  StockModel(symbol: 'RELIANCE', name: 'Reliance Industries', previousClosePaise: 295000),
  StockModel(symbol: 'TCS', name: 'Tata Consultancy Services', previousClosePaise: 410000),
  StockModel(symbol: 'INFY', name: 'Infosys', previousClosePaise: 185000),
  StockModel(symbol: 'HDFCBANK', name: 'HDFC Bank', previousClosePaise: 172000),
  StockModel(symbol: 'ICICIBANK', name: 'ICICI Bank', previousClosePaise: 128000),
  StockModel(symbol: 'SBIN', name: 'State Bank of India', previousClosePaise: 82000),
  StockModel(symbol: 'ITC', name: 'ITC', previousClosePaise: 47500),
  StockModel(symbol: 'LT', name: 'Larsen & Toubro', previousClosePaise: 365000),
  StockModel(symbol: 'BHARTIARTL', name: 'Bharti Airtel', previousClosePaise: 158000),
  StockModel(symbol: 'AXISBANK', name: 'Axis Bank', previousClosePaise: 118000),
];

/// A made-up market that behaves like a real feed.
///
/// Ticks are produced in batches every 50 ms: one timer reads the requested
/// rate and emits that many ticks, so a 200 tick/s feed costs one timer wake per
/// 50 ms instead of one per tick. Each symbol owns a broadcast stream, so a row
/// bound to one symbol is never rebuilt by another symbol's tick.
@LazySingleton(as: MarketFeedDataSource)
class MockMarketFeedDataSource implements MarketFeedDataSource {
  /// Creates the feed.
  ///
  /// The generator is seeded with a constant so a run is reproducible. It is
  /// not a constructor parameter: the dependency container builds this class and
  /// would try to resolve an `int` from itself.
  MockMarketFeedDataSource() : _random = math.Random(_defaultSeed) {
    for (final stock in _stockUniverse) {
      _tickers[stock.symbol] = _SymbolTicker(
        QuoteModel(
          symbol: stock.symbol,
          ltpPaise: stock.previousClosePaise,
          previousClosePaise: stock.previousClosePaise,
          direction: 0,
        ),
      );
    }
  }

  static const int _defaultSeed = 7;
  static const int _batchIntervalMs = 50;
  static const int _tickSizePaise = 5;
  static const int _maxStepDivisor = 2000;
  static const int _circuitBandPercent = 10;

  final math.Random _random;
  final Map<String, _SymbolTicker> _tickers = <String, _SymbolTicker>{};
  final StreamController<int> _tickRateController = StreamController<int>.broadcast();

  Timer? _tickTimer;
  int _tickRate = MarketLimits.defaultTickRate;
  double _carry = 0;

  @override
  List<StockModel> get stocks => _stockUniverse;

  @override
  QuoteModel latestQuote(String symbol) => _tickerFor(symbol).quote;

  @override
  Stream<QuoteModel> watchQuote(String symbol) {
    final _SymbolTicker ticker;
    try {
      ticker = _tickerFor(symbol);
    } on UnknownSymbolException catch (error) {
      return Stream<QuoteModel>.error(error);
    }
    return Stream<QuoteModel>.multi((controller) {
      controller.add(ticker.quote);
      final subscription = ticker.updates.stream.listen(
        controller.add,
        onError: controller.addError,
        onDone: controller.close,
      );
      controller.onCancel = subscription.cancel;
    });
  }

  @override
  int get tickRate => _tickRate;

  @override
  Stream<int> watchTickRate() => _tickRateController.stream;

  @override
  void setTickRate(int ticksPerSecond) {
    final clamped = ticksPerSecond.clamp(MarketLimits.minTickRate, MarketLimits.maxTickRate);
    if (clamped == _tickRate) return;
    _tickRate = clamped;
    _tickRateController.add(_tickRate);
  }

  @override
  void start() {
    _tickTimer ??= Timer.periodic(const Duration(milliseconds: _batchIntervalMs), _onBatch);
  }

  @override
  void dispose() {
    _tickTimer?.cancel();
    _tickTimer = null;
    for (final ticker in _tickers.values) {
      unawaited(ticker.updates.close());
    }
    unawaited(_tickRateController.close());
  }

  _SymbolTicker _tickerFor(String symbol) {
    final ticker = _tickers[symbol];
    if (ticker == null) throw UnknownSymbolException(symbol);
    return ticker;
  }

  void _onBatch(Timer timer) {
    _carry += _tickRate * _batchIntervalMs / 1000;
    final ticks = _carry.floor();
    _carry -= ticks;
    for (var i = 0; i < ticks; i++) {
      _emitTick();
    }
  }

  void _emitTick() {
    final stock = _stockUniverse[_random.nextInt(_stockUniverse.length)];
    final ticker = _tickers[stock.symbol]!;
    final current = ticker.quote;

    final maxStep = math.max(_tickSizePaise, current.ltpPaise ~/ _maxStepDivisor);
    var step = _random.nextInt(maxStep * 2 + 1) - maxStep;
    step = (step / _tickSizePaise).round() * _tickSizePaise;
    if (step == 0) return;

    // Keep every symbol inside a 10% band around its previous close, the way a
    // circuit filter would on a real exchange.
    final lowerBound = current.previousClosePaise * (100 - _circuitBandPercent) ~/ 100;
    final upperBound = current.previousClosePaise * (100 + _circuitBandPercent) ~/ 100;
    final next = (current.ltpPaise + step).clamp(lowerBound, upperBound).toInt();
    if (next == current.ltpPaise) return;

    ticker.quote = QuoteModel(
      symbol: stock.symbol,
      ltpPaise: next,
      previousClosePaise: current.previousClosePaise,
      direction: next > current.ltpPaise ? 1 : -1,
    );
    ticker.updates.add(ticker.quote);
  }
}

/// Holds the latest quote of one symbol and the stream its listeners share.
class _SymbolTicker {
  _SymbolTicker(this.quote);

  QuoteModel quote;
  final StreamController<QuoteModel> updates = StreamController<QuoteModel>.broadcast();
}
