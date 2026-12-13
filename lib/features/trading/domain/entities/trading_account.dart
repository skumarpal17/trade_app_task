import 'package:trade_app_task/features/trading/domain/entities/holding.dart';
import 'package:trade_app_task/features/trading/domain/entities/order.dart';
import 'package:trade_app_task/features/trading/domain/entities/order_side.dart';

class TradingAccount {
  TradingAccount({
    required this.balancePaise,
    Map<String, Holding> holdings = const {},
    List<Order> orders = const [],
  })  : holdings = Map.unmodifiable(holdings),
        orders = List.unmodifiable(orders);

  static const initialBalancePaise = 10000000;

  factory TradingAccount.initial() =>
      TradingAccount(balancePaise: initialBalancePaise);

  final int balancePaise;
  final Map<String, Holding> holdings;

  /// Newest first.
  final List<Order> orders;

  int heldQuantity(String symbol) => holdings[symbol]?.quantity ?? 0;

  TradingAccount apply(Order order) {
    final updatedHoldings = Map<String, Holding>.of(holdings);
    final current = holdings[order.symbol];

    switch (order.side) {
      case OrderSide.buy:
        final base = current ??
            Holding(symbol: order.symbol, quantity: 0, investedPaise: 0);
        updatedHoldings[order.symbol] = base.buy(order.quantity, order.pricePaise);
      case OrderSide.sell:
        final remaining = current?.sell(order.quantity);
        if (remaining == null) {
          updatedHoldings.remove(order.symbol);
        } else {
          updatedHoldings[order.symbol] = remaining;
        }
    }

    final balanceChange =
        order.side == OrderSide.buy ? -order.valuePaise : order.valuePaise;

    return TradingAccount(
      balancePaise: balancePaise + balanceChange,
      holdings: updatedHoldings,
      orders: [order, ...orders],
    );
  }
}
