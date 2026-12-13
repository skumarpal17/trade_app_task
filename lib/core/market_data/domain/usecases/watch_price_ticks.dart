import 'package:trade_app_task/core/market_data/domain/entities/price_tick.dart';
import 'package:trade_app_task/core/market_data/domain/repositories/market_data_repository.dart';

class WatchPriceTicks {
  const WatchPriceTicks(this._repository);

  final MarketDataRepository _repository;

  Stream<PriceTick> call() => _repository.watchPriceTicks();
}
