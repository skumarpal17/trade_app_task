import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trade_app_task/core/market_data/domain/entities/price_tick.dart';
import 'package:trade_app_task/core/market_data/domain/entities/stock.dart';
import 'package:trade_app_task/core/market_data/domain/entities/tick_rate.dart';
import 'package:trade_app_task/core/market_data/market_data_injection.dart';

final stocksProvider = Provider<List<Stock>>(
  (ref) => ref.watch(getStocksProvider)(),
);

final tickRateProvider = NotifierProvider<TickRateNotifier, double>(
  TickRateNotifier.new,
);

class TickRateNotifier extends Notifier<double> {
  @override
  double build() => TickRate.defaultPerStock;

  void setRate(double ticksPerSecondPerStock) {
    ref.read(setTickRateProvider)(ticksPerSecondPerStock);
    state = ticksPerSecondPerStock;
  }
}

final livePricesProvider =
    NotifierProvider<LivePricesNotifier, Map<String, Stock>>(
  LivePricesNotifier.new,
);

/// Ticks are buffered and applied once per frame, so a burst of ticks
/// causes at most one rebuild per frame (latest price per symbol wins).
class LivePricesNotifier extends Notifier<Map<String, Stock>> {
  final _pending = <String, int>{};
  bool _flushScheduled = false;

  @override
  Map<String, Stock> build() {
    final subscription = ref.watch(watchPriceTicksProvider)().listen(_onTick);
    ref.onDispose(() {
      subscription.cancel();
      _pending.clear();
    });

    final stocks = ref.watch(getStocksProvider)();
    return {for (final stock in stocks) stock.symbol: stock};
  }

  void _onTick(PriceTick tick) {
    _pending[tick.symbol] = tick.pricePaise;
    if (_flushScheduled) return;

    _flushScheduled = true;
    SchedulerBinding.instance.scheduleFrameCallback((_) => _flush());
  }

  void _flush() {
    _flushScheduled = false;
    if (_pending.isEmpty) return;

    final next = Map<String, Stock>.of(state);
    _pending.forEach((symbol, pricePaise) {
      final stock = next[symbol];
      if (stock != null) next[symbol] = stock.copyWith(pricePaise: pricePaise);
    });
    _pending.clear();
    state = next;
  }
}

final liveStockProvider = Provider.autoDispose.family<Stock?, String>(
  (ref, symbol) => ref.watch(livePricesProvider.select((map) => map[symbol])),
);
