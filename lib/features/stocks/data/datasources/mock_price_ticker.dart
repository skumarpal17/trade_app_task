import 'dart:async';
import 'dart:math';

class MockPriceTicker {
  MockPriceTicker({
    Random? random,
    this.interval = const Duration(seconds: 1),
  }) : _random = random ?? Random();

  final Random _random;
  final Duration interval;

  Stream<Map<String, int>> ticks(Map<String, int> seedPrices) {
    final prices = Map<String, int>.of(seedPrices);

    return Stream.periodic(interval, (_) {
      final changed = <String, int>{};

      for (final symbol in prices.keys.toList()) {
        if (_random.nextDouble() > 0.4) continue;

        final current = prices[symbol]!;
        final basisPoints = _random.nextInt(31) - 15; 
        final delta = current * basisPoints ~/ 10000;
        if (delta == 0) continue;

        final next = max(100, current + delta);
        prices[symbol] = next;
        changed[symbol] = next;
      }

      return changed;
    }).where((changed) => changed.isNotEmpty);
  }
}
