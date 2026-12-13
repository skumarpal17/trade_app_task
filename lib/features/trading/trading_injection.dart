import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trade_app_task/core/market_data/market_data_injection.dart';
import 'package:trade_app_task/core/storage/shared_prefs_provider.dart';
import 'package:trade_app_task/features/trading/data/datasources/trading_local_datasource.dart';
import 'package:trade_app_task/features/trading/data/repositories/trading_repository_impl.dart';
import 'package:trade_app_task/features/trading/domain/repositories/trading_repository.dart';
import 'package:trade_app_task/features/trading/domain/usecases/get_trading_account.dart';
import 'package:trade_app_task/features/trading/domain/usecases/place_order.dart';

final tradingLocalDataSourceProvider = Provider(
  (ref) => TradingLocalDataSource(ref.watch(sharedPreferencesProvider)),
);

final tradingRepositoryProvider = Provider<TradingRepository>(
  (ref) => TradingRepositoryImpl(ref.watch(tradingLocalDataSourceProvider)),
);

final getTradingAccountProvider = Provider(
  (ref) => GetTradingAccount(ref.watch(tradingRepositoryProvider)),
);

final placeOrderProvider = Provider(
  (ref) => PlaceOrder(
    ref.watch(tradingRepositoryProvider),
    ref.watch(marketDataRepositoryProvider),
  ),
);
