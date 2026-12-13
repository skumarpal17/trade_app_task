import 'package:trade_app_task/core/market_data/domain/repositories/market_data_repository.dart';

class SetTickRate {
  const SetTickRate(this._repository);

  final MarketDataRepository _repository;

  void call(double ticksPerSecondPerStock) =>
      _repository.setTickRate(ticksPerSecondPerStock);
}
