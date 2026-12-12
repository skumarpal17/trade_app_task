import 'package:trade_app_task/features/stocks/domain/entities/stock.dart';
import 'package:trade_app_task/features/stocks/domain/repositories/stock_repository.dart';

class GetStocks {
  const GetStocks(this._repository);

  final StockRepository _repository;

  List<Stock> call() => _repository.getStocks();
}