import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trade_app_task/features/stocks/data/datasources/mock_market_feed.dart';
import 'package:trade_app_task/features/stocks/data/datasources/stock_mock_datasource.dart';
import 'package:trade_app_task/features/stocks/data/repositories/stock_repository_impl.dart';
import 'package:trade_app_task/features/stocks/domain/entities/price_tick.dart';
import 'package:trade_app_task/features/stocks/domain/entities/stock.dart';
import 'package:trade_app_task/features/stocks/domain/repositories/stock_repository.dart';
import 'package:trade_app_task/features/stocks/domain/usecases/get_stocks.dart';
import 'package:trade_app_task/features/stocks/domain/usecases/watch_price_ticks.dart';

// Dependency injection: each layer gets the one below it via a provider.
final stockDataSourceProvider = Provider((ref) => const StockMockDataSource());

/// Ticks per second per stock (debug setting).
final tickRateProvider = NotifierProvider<TickRateNotifier, double>(
  TickRateNotifier.new,
);

class TickRateNotifier extends Notifier<double> {
  @override
  double build() => MarketFeedConfig.defaultTicksPerSecondPerStock;

  void setRate(double ticksPerSecondPerStock) => state = ticksPerSecondPerStock;
}

final marketFeedProvider = Provider<MockMarketFeed>((ref) {
  final feed = MockMarketFeed(
    seedPrices: {
      for (final json in ref.watch(stockDataSourceProvider).fetchStocks())
        json['symbol'] as String: json['price'] as int,
    },
    ticksPerSecondPerStock: ref.read(tickRateProvider),
  );
  ref.listen<double>(tickRateProvider, (_, rate) => feed.setTicksPerSecond(rate));
  ref.onDispose(feed.dispose);
  return feed;
});

final stockRepositoryProvider = Provider<StockRepository>(
  (ref) => StockRepositoryImpl(
    ref.watch(stockDataSourceProvider),
    ref.watch(marketFeedProvider),
  ),
);

final getStocksProvider = Provider(
  (ref) => GetStocks(ref.watch(stockRepositoryProvider)),
);

final watchPriceTicksProvider = Provider(
  (ref) => WatchPriceTicks(ref.watch(stockRepositoryProvider)),
);

final stocksProvider = Provider<List<Stock>>(
  (ref) => ref.watch(getStocksProvider)(),
);


final livePricesProvider =
    NotifierProvider<LivePricesNotifier, Map<String, Stock>>(
  LivePricesNotifier.new,
);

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
