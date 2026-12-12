
import 'package:trade_app_task/features/stocks/data/datasources/stock_mock_datasource.dart';
import 'package:trade_app_task/features/stocks/data/models/stock_model.dart';
import 'package:trade_app_task/features/stocks/domain/entities/stock.dart';
import 'package:trade_app_task/features/stocks/domain/repositories/stock_repository.dart';

class StockRepositoryImpl implements StockRepository {
  const StockRepositoryImpl(this._dataSource);

  final StockMockDataSource _dataSource;

  @override
  List<Stock> getStocks() =>
      _dataSource.fetchStocks().map(StockModel.fromJson).toList();
}