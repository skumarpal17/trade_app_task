import 'package:trade_app_task/features/trading/domain/entities/order.dart';
import 'package:trade_app_task/features/trading/domain/entities/order_error.dart';
import 'package:trade_app_task/features/trading/domain/entities/trading_account.dart';

sealed class OrderResult {
  const OrderResult();
}

class OrderPlaced extends OrderResult {
  const OrderPlaced(this.order, this.account);

  final Order order;
  final TradingAccount account;
}

class OrderRejected extends OrderResult {
  const OrderRejected(this.error);

  final OrderError error;
}
