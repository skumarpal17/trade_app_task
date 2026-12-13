import 'package:trade_app_task/features/trading/data/datasources/trading_local_datasource.dart';
import 'package:trade_app_task/features/trading/data/models/trading_account_model.dart';
import 'package:trade_app_task/features/trading/domain/entities/trading_account.dart';
import 'package:trade_app_task/features/trading/domain/repositories/trading_repository.dart';

class TradingRepositoryImpl implements TradingRepository {
  const TradingRepositoryImpl(this._dataSource);

  final TradingLocalDataSource _dataSource;

  @override
  TradingAccount getAccount() {
    final json = _dataSource.readAccount();
    if (json == null) return TradingAccount.initial();

    try {
      return TradingAccountModel.fromJson(json);
    } catch (_) {
      return TradingAccount.initial();
    }
  }

  @override
  Future<void> saveAccount(TradingAccount account) =>
      _dataSource.writeAccount(TradingAccountModel.toJson(account));
}
