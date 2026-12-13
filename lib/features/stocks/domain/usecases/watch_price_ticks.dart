import 'package:trade_app_task/features/stocks/domain/entities/price_tick.dart';
import 'package:trade_app_task/features/stocks/domain/repositories/stock_repository.dart';

class WatchPriceTicks {
  const WatchPriceTicks(this._repository);

  final StockRepository _repository;

  Stream<PriceTick> call() => _repository.watchPriceTicks();
}
