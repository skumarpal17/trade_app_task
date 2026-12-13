import 'package:trade_app_task/core/market_data/domain/entities/price_tick.dart';

/// Source of live prices. The mock can be swapped for a WebSocket feed.
abstract class MarketFeedDataSource {
  Stream<PriceTick> get ticks;

  int? priceOf(String symbol);

  void setTicksPerSecond(double ticksPerSecondPerStock);

  void dispose();
}
