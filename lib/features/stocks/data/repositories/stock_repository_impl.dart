import 'package:trade_app_task/features/stocks/data/datasources/mock_market_feed.dart';
import 'package:trade_app_task/features/stocks/data/datasources/stock_mock_datasource.dart';
import 'package:trade_app_task/features/stocks/data/models/stock_model.dart';
import 'package:trade_app_task/features/stocks/domain/entities/price_tick.dart';
import 'package:trade_app_task/features/stocks/domain/entities/stock.dart';
import 'package:trade_app_task/features/stocks/domain/repositories/stock_repository.dart';

class StockRepositoryImpl implements StockRepository {
  const StockRepositoryImpl(this._dataSource, this._feed);

  final StockMockDataSource _dataSource;
  final MockMarketFeed _feed;

  @override
  List<Stock> getStocks() => _dataSource.fetchStocks().map((json) {
        final stock = StockModel.fromJson(json);
        final livePrice = _feed.priceOf(stock.symbol);
        return livePrice == null ? stock : stock.copyWith(pricePaise: livePrice);
      }).toList();

  @override
  Stream<PriceTick> watchPriceTicks() => _feed.ticks;
}
