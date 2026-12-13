import 'package:trade_app_task/features/trading/domain/entities/holding.dart';
import 'package:trade_app_task/features/trading/domain/entities/order.dart';
import 'package:trade_app_task/features/trading/domain/entities/order_side.dart';
import 'package:trade_app_task/features/trading/domain/entities/trading_account.dart';

class TradingAccountModel {
  TradingAccountModel._();

  static TradingAccount fromJson(Map<String, dynamic> json) => TradingAccount(
        balancePaise: json['balancePaise'] as int,
        holdings: {
          for (final item in json['holdings'] as List? ?? const [])
            (item as Map)['symbol'] as String: _holdingFromJson(item),
        },
        orders: [
          for (final item in json['orders'] as List? ?? const [])
            _orderFromJson(item as Map),
        ],
      );

  static Map<String, dynamic> toJson(TradingAccount account) => {
        'balancePaise': account.balancePaise,
        'holdings': [
          for (final h in account.holdings.values)
            {
              'symbol': h.symbol,
              'quantity': h.quantity,
              'investedPaise': h.investedPaise,
            },
        ],
        'orders': [
          for (final o in account.orders)
            {
              'id': o.id,
              'symbol': o.symbol,
              'side': o.side.name,
              'quantity': o.quantity,
              'pricePaise': o.pricePaise,
              'placedAt': o.placedAt.toIso8601String(),
            },
        ],
      };

  static Holding _holdingFromJson(Map json) => Holding(
        symbol: json['symbol'] as String,
        quantity: json['quantity'] as int,
        investedPaise: json['investedPaise'] as int,
      );

  static Order _orderFromJson(Map json) => Order(
        id: json['id'] as String,
        symbol: json['symbol'] as String,
        side: OrderSide.values.byName(json['side'] as String),
        quantity: json['quantity'] as int,
        pricePaise: json['pricePaise'] as int,
        placedAt: DateTime.parse(json['placedAt'] as String),
      );
}
