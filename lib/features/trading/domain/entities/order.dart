import 'package:trade_app_task/features/trading/domain/entities/order_side.dart';

class Order {
  const Order({
    required this.id,
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.pricePaise,
    required this.placedAt,
  });

  final String id;
  final String symbol;
  final OrderSide side;
  final int quantity;
  final int pricePaise;
  final DateTime placedAt;

  int get valuePaise => quantity * pricePaise;
}
