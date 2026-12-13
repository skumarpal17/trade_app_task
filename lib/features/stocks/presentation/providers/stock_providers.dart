import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trade_app_task/features/stocks/data/datasources/mock_price_ticker.dart';
import 'package:trade_app_task/features/stocks/data/datasources/stock_mock_datasource.dart';
import 'package:trade_app_task/features/stocks/data/repositories/stock_repository_impl.dart';
import 'package:trade_app_task/features/stocks/domain/entities/stock.dart';
import 'package:trade_app_task/features/stocks/domain/repositories/stock_repository.dart';
import 'package:trade_app_task/features/stocks/domain/usecases/get_stocks.dart';
import 'package:trade_app_task/features/stocks/domain/usecases/watch_price_ticks.dart';

// Dependency injection: each layer gets the one below it via a provider.
final stockDataSourceProvider = Provider((ref) => const StockMockDataSource());

final priceTickerProvider = Provider((ref) => MockPriceTicker());

final stockRepositoryProvider = Provider<StockRepository>(
  (ref) => StockRepositoryImpl(
    ref.watch(stockDataSourceProvider),
    ref.watch(priceTickerProvider),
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
  @override
  Map<String, Stock> build() {
    final subscription = ref.watch(watchPriceTicksProvider)().listen(_applyTicks);
    ref.onDispose(subscription.cancel);

    return {for (final stock in ref.watch(stocksProvider)) stock.symbol: stock};
  }

  void _applyTicks(Map<String, int> ticks) {
    final next = Map<String, Stock>.of(state);
    ticks.forEach((symbol, pricePaise) {
      final stock = next[symbol];
      if (stock != null) next[symbol] = stock.copyWith(pricePaise: pricePaise);
    });
    state = next;
  }
}

final liveStockProvider = Provider.family<Stock?, String>(
  (ref, symbol) => ref.watch(livePricesProvider.select((map) => map[symbol])),
);
