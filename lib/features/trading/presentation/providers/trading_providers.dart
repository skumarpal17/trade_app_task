import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trade_app_task/features/trading/domain/entities/order_result.dart';
import 'package:trade_app_task/features/trading/domain/entities/order_side.dart';
import 'package:trade_app_task/features/trading/domain/entities/trading_account.dart';
import 'package:trade_app_task/features/trading/trading_injection.dart';

final tradingAccountProvider =
    NotifierProvider<TradingAccountNotifier, TradingAccount>(
  TradingAccountNotifier.new,
);

class TradingAccountNotifier extends Notifier<TradingAccount> {
  @override
  TradingAccount build() => ref.watch(getTradingAccountProvider)();

  Future<OrderResult> placeOrder({
    required String symbol,
    required OrderSide side,
    required int? quantity,
  }) async {
    final result = await ref.read(placeOrderProvider)(
      symbol: symbol,
      side: side,
      quantity: quantity,
    );
    if (result is OrderPlaced) state = result.account;
    return result;
  }
}
