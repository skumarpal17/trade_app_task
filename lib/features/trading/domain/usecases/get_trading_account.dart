import 'package:trade_app_task/features/trading/domain/entities/trading_account.dart';
import 'package:trade_app_task/features/trading/domain/repositories/trading_repository.dart';

class GetTradingAccount {
  const GetTradingAccount(this._repository);

  final TradingRepository _repository;

  TradingAccount call() => _repository.getAccount();
}
