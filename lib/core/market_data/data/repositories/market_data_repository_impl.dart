import 'package:trade_app_task/core/market_data/data/datasources/market_feed_datasource.dart';
import 'package:trade_app_task/core/market_data/data/datasources/stock_mock_datasource.dart';
import 'package:trade_app_task/core/market_data/data/models/stock_model.dart';
import 'package:trade_app_task/core/market_data/domain/entities/price_tick.dart';
import 'package:trade_app_task/core/market_data/domain/entities/stock.dart';
import 'package:trade_app_task/core/market_data/domain/repositories/market_data_repository.dart';

class MarketDataRepositoryImpl implements MarketDataRepository {
  const MarketDataRepositoryImpl(this._stockDataSource, this._feed);

  final StockMockDataSource _stockDataSource;
  final MarketFeedDataSource _feed;

  @override
  List<Stock> getStocks() => _stockDataSource.fetchStocks().map((json) {
        final stock = StockModel.fromJson(json);
        final livePrice = _feed.priceOf(stock.symbol);
        return livePrice == null ? stock : stock.copyWith(pricePaise: livePrice);
      }).toList();

  @override
  Stream<PriceTick> watchPriceTicks() => _feed.ticks;

  @override
  int? getLastTradedPrice(String symbol) => _feed.priceOf(symbol);

  @override
  void setTickRate(double ticksPerSecondPerStock) =>
      _feed.setTicksPerSecond(ticksPerSecondPerStock);
}
