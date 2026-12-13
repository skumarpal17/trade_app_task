import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trade_app_task/core/market_data/data/datasources/market_feed_datasource.dart';
import 'package:trade_app_task/core/market_data/data/datasources/mock_market_feed.dart';
import 'package:trade_app_task/core/market_data/data/datasources/stock_mock_datasource.dart';
import 'package:trade_app_task/core/market_data/data/repositories/market_data_repository_impl.dart';
import 'package:trade_app_task/core/market_data/domain/entities/tick_rate.dart';
import 'package:trade_app_task/core/market_data/domain/repositories/market_data_repository.dart';
import 'package:trade_app_task/core/market_data/domain/usecases/get_stocks.dart';
import 'package:trade_app_task/core/market_data/domain/usecases/set_tick_rate.dart';
import 'package:trade_app_task/core/market_data/domain/usecases/watch_price_ticks.dart';

final stockDataSourceProvider = Provider((ref) => const StockMockDataSource());

final marketFeedProvider = Provider<MarketFeedDataSource>((ref) {
  final feed = MockMarketFeed(
    seedPrices: {
      for (final json in ref.watch(stockDataSourceProvider).fetchStocks())
        json['symbol'] as String: json['price'] as int,
    },
    ticksPerSecondPerStock: TickRate.defaultPerStock,
  );
  ref.onDispose(feed.dispose);
  return feed;
});

final marketDataRepositoryProvider = Provider<MarketDataRepository>(
  (ref) => MarketDataRepositoryImpl(
    ref.watch(stockDataSourceProvider),
    ref.watch(marketFeedProvider),
  ),
);

final getStocksProvider = Provider(
  (ref) => GetStocks(ref.watch(marketDataRepositoryProvider)),
);

final watchPriceTicksProvider = Provider(
  (ref) => WatchPriceTicks(ref.watch(marketDataRepositoryProvider)),
);

final setTickRateProvider = Provider(
  (ref) => SetTickRate(ref.watch(marketDataRepositoryProvider)),
);
