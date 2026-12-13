import 'package:trade_app_task/features/stocks/domain/entities/price_tick.dart';
import 'package:trade_app_task/features/stocks/domain/entities/stock.dart';

abstract class StockRepository {
  /// Available stocks with their CURRENT price from the feed.
  List<Stock> getStocks();

  /// Live trade prints, one event per tick.
  Stream<PriceTick> watchPriceTicks();
}
