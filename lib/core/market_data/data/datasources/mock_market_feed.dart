import 'dart:async';
import 'dart:math';

import 'package:trade_app_task/core/market_data/data/datasources/market_feed_datasource.dart';
import 'package:trade_app_task/core/market_data/domain/entities/price_tick.dart';

/// Each stock ticks independently at random moments, in 5-paise steps.
/// The timer only runs while someone is listening.
class MockMarketFeed implements MarketFeedDataSource {
  MockMarketFeed({
    required Map<String, int> seedPrices,
    required double ticksPerSecondPerStock,
    Random? random,
  })  : _prices = Map.of(seedPrices),
        _symbols = seedPrices.keys.toList(),
        _ticksPerSecondPerStock = ticksPerSecondPerStock,
        _random = random ?? Random() {
    _controller = StreamController<PriceTick>.broadcast(
      onListen: _start,
      onCancel: _stop,
    );
  }

  static const tickSizePaise = 5;
  static const _minPricePaise = 100;

  final Map<String, int> _prices;
  final List<String> _symbols;
  final Random _random;
  late final StreamController<PriceTick> _controller;

  double _ticksPerSecondPerStock;
  Timer? _timer;

  @override
  Stream<PriceTick> get ticks => _controller.stream;

  @override
  int? priceOf(String symbol) => _prices[symbol];

  @override
  void setTicksPerSecond(double ticksPerSecondPerStock) {
    _ticksPerSecondPerStock = ticksPerSecondPerStock;
    if (_timer != null) {
      _stop();
      _start();
    }
  }

  @override
  void dispose() {
    _stop();
    _controller.close();
  }

  void _start() {
    final ticksPerSecond = _ticksPerSecondPerStock * _symbols.length;
    if (ticksPerSecond <= 0) return;

    final intervalMicros = (Duration.microsecondsPerSecond / ticksPerSecond).round();
    _timer = Timer.periodic(
      Duration(microseconds: max(1000, intervalMicros)),
      (_) => _emitTick(),
    );
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
  }

  void _emitTick() {
    final symbol = _symbols[_random.nextInt(_symbols.length)];
    final current = _prices[symbol]!;

    final basisPoints = _random.nextInt(21) - 10;
    var delta = (current * basisPoints ~/ 10000) ~/ tickSizePaise * tickSizePaise;
    if (delta == 0) delta = _random.nextBool() ? tickSizePaise : -tickSizePaise;

    final next = max(_minPricePaise, current + delta);
    _prices[symbol] = next;
    _controller.add(PriceTick(symbol: symbol, pricePaise: next));
  }
}
