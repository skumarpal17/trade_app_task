import 'package:trade_app_task/core/market_data/domain/repositories/market_data_repository.dart';
import 'package:trade_app_task/features/trading/domain/entities/order.dart';
import 'package:trade_app_task/features/trading/domain/entities/order_result.dart';
import 'package:trade_app_task/features/trading/domain/entities/order_side.dart';
import 'package:trade_app_task/features/trading/domain/repositories/trading_repository.dart';
import 'package:trade_app_task/features/trading/domain/services/order_rules.dart';

/// Executes a market order at the LTP read at the moment of the call.
class PlaceOrder {
  PlaceOrder(
    this._tradingRepository,
    this._marketDataRepository, {
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final TradingRepository _tradingRepository;
  final MarketDataRepository _marketDataRepository;
  final DateTime Function() _clock;

  Future<OrderResult> call({
    required String symbol,
    required OrderSide side,
    required int? quantity,
  }) async {
    final account = _tradingRepository.getAccount();
    final ltpPaise = _marketDataRepository.getLastTradedPrice(symbol);

    final error = OrderRules.validate(
      account: account,
      symbol: symbol,
      side: side,
      quantity: quantity,
      pricePaise: ltpPaise,
    );
    if (error != null) return OrderRejected(error);

    final placedAt = _clock();
    final order = Order(
      id: placedAt.microsecondsSinceEpoch.toString(),
      symbol: symbol,
      side: side,
      quantity: quantity!,
      pricePaise: ltpPaise!,
      placedAt: placedAt,
    );

    final updated = account.apply(order);
    await _tradingRepository.saveAccount(updated);
    return OrderPlaced(order, updated);
  }
}
