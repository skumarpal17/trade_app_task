import 'package:trade_app_task/features/stocks/domain/repositories/stock_repository.dart';

class WatchPriceTicks {
  const WatchPriceTicks(this._repository);

  final StockRepository _repository;

  Stream<Map<String, int>> call() => _repository.watchPriceTicks();
}
