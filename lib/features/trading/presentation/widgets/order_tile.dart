import 'package:flutter/material.dart';
import 'package:trade_app_task/core/theme/app_colors.dart';
import 'package:trade_app_task/core/utils/price_formatter.dart';
import 'package:trade_app_task/features/trading/domain/entities/order.dart';
import 'package:trade_app_task/features/trading/domain/entities/order_side.dart';

class OrderTile extends StatelessWidget {
  const OrderTile({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final isBuy = order.side == OrderSide.buy;
    final time = order.placedAt;
    String two(int n) => n.toString().padLeft(2, '0');

    return ListTile(
      leading: Text(
        isBuy ? 'BUY' : 'SELL',
        style: TextStyle(
          color: isBuy ? AppColors.up : AppColors.down,
          fontWeight: FontWeight.w600,
        ),
      ),
      title: Text('${order.quantity} ${order.symbol}'),
      subtitle: Text(
        '${two(time.day)}/${two(time.month)} ${two(time.hour)}:${two(time.minute)}',
      ),
      trailing: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(formatPaise(order.valuePaise), style: AppColors.numeric),
          Text(
            '@ ${formatPaise(order.pricePaise)}',
            style: AppColors.numeric.copyWith(fontSize: 12),
          ),
        ],
      ),
    );
  }
}
