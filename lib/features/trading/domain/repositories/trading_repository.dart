import 'package:trade_app_task/features/trading/domain/entities/trading_account.dart';

abstract class TradingRepository {
  TradingAccount getAccount();

  Future<void> saveAccount(TradingAccount account);
}
