import 'dart:async';
import 'dart:math';
import 'package:trade_app_task/features/stocks/domain/entities/price_tick.dart';

class MarketFeedConfig {
  MarketFeedConfig._();

  /// Liquid NSE stocks trade roughly 1–3 times a second.
  static const defaultTicksPerSecondPerStock = 2.0;

  /// Debug menu options. 5+ per stock = 50+ ticks/sec overall (stress level).
  static const tickRateOptions = [1.0, 2.0, 5.0, 10.0, 20.0];

  /// NSE tick size: prices move in multiples of 5 paise.
  static const tickSizePaise = 5;
}


class MockMarketFeed {
  MockMarketFeed({
    required Map<String, int> seedPrices,
    double ticksPerSecondPerStock = MarketFeedConfig.defaultTicksPerSecondPerStock,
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

  final Map<String, int> _prices;
  final List<String> _symbols;
  final Random _random;
  late final StreamController<PriceTick> _controller;

  double _ticksPerSecondPerStock;
  Timer? _timer;

  Stream<PriceTick> get ticks => _controller.stream;

  double get ticksPerSecondPerStock => _ticksPerSecondPerStock;

  int? priceOf(String symbol) => _prices[symbol];

  void setTicksPerSecond(double ticksPerSecondPerStock) {
    _ticksPerSecondPerStock = ticksPerSecondPerStock;
    if (_timer != null) {
      _stop();
      _start();
    }
  }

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

    // Random walk: -0.10% .. +0.10%, rounded to the 5-paise tick size.
    const step = MarketFeedConfig.tickSizePaise;
    final basisPoints = _random.nextInt(21) - 10;
    var delta = (current * basisPoints ~/ 10000) ~/ step * step;
    if (delta == 0) delta = _random.nextBool() ? step : -step;

    final next = max(100, current + delta);
    _prices[symbol] = next;
    _controller.add(PriceTick(symbol: symbol, pricePaise: next));
  }
}
