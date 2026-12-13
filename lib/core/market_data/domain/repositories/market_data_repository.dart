import 'package:trade_app_task/core/market_data/domain/entities/price_tick.dart';
import 'package:trade_app_task/core/market_data/domain/entities/stock.dart';

abstract class MarketDataRepository {
  List<Stock> getStocks();

  Stream<PriceTick> watchPriceTicks();

  void setTickRate(double ticksPerSecondPerStock);
}
