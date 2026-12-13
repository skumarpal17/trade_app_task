import 'package:trade_app_task/core/market_data/domain/entities/stock.dart';
import 'package:trade_app_task/core/market_data/domain/repositories/market_data_repository.dart';

class GetStocks {
  const GetStocks(this._repository);

  final MarketDataRepository _repository;

  List<Stock> call() => _repository.getStocks();
}
