import 'package:trade_app_task/features/stocks/data/datasources/mock_price_ticker.dart';
import 'package:trade_app_task/features/stocks/data/datasources/stock_mock_datasource.dart';
import 'package:trade_app_task/features/stocks/data/models/stock_model.dart';
import 'package:trade_app_task/features/stocks/domain/entities/stock.dart';
import 'package:trade_app_task/features/stocks/domain/repositories/stock_repository.dart';

class StockRepositoryImpl implements StockRepository {
  const StockRepositoryImpl(this._dataSource, this._ticker);

  final StockMockDataSource _dataSource;
  final MockPriceTicker _ticker;

  @override
  List<Stock> getStocks() =>
      _dataSource.fetchStocks().map(StockModel.fromJson).toList();

  @override
  Stream<Map<String, int>> watchPriceTicks() => _ticker.ticks({
        for (final stock in getStocks()) stock.symbol: stock.pricePaise,
      });
}
