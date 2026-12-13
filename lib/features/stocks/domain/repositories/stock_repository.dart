import 'package:trade_app_task/features/stocks/domain/entities/stock.dart';

abstract class StockRepository {
  List<Stock> getStocks();

  // Live price updates: each event holds only the symbols that changed.
  Stream<Map<String, int>> watchPriceTicks();
}
