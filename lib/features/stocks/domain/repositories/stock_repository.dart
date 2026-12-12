
import 'package:trade_app_task/features/stocks/domain/entities/stock.dart';

abstract class StockRepository {
  List<Stock> getStocks();
}