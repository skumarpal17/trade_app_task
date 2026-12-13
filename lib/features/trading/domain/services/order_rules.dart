import 'package:trade_app_task/features/trading/domain/entities/order_error.dart';
import 'package:trade_app_task/features/trading/domain/entities/order_side.dart';
import 'package:trade_app_task/features/trading/domain/entities/trading_account.dart';

class OrderRules {
  OrderRules._();

  static const maxQuantity = 100000;

  /// Parses user input; only whole positive numbers are valid quantities.
  static int? parseQuantity(String input) {
    final text = input.trim();
    if (!RegExp(r'^\d+$').hasMatch(text)) return null;
    return int.tryParse(text);
  }

  static OrderError? validate({
    required TradingAccount account,
    required String symbol,
    required OrderSide side,
    required int? quantity,
    required int? pricePaise,
  }) {
    if (quantity == null || quantity <= 0) return OrderError.invalidQuantity;
    if (quantity > maxQuantity) return OrderError.quantityTooLarge;
    if (pricePaise == null || pricePaise <= 0) return OrderError.priceUnavailable;

    switch (side) {
      case OrderSide.buy:
        if (quantity * pricePaise > account.balancePaise) {
          return OrderError.insufficientBalance;
        }
      case OrderSide.sell:
        if (quantity > account.heldQuantity(symbol)) {
          return OrderError.insufficientHoldings;
        }
    }
    return null;
  }
}
