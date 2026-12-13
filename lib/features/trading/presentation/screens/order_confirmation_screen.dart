import 'package:flutter/material.dart';
import 'package:trade_app_task/core/theme/app_colors.dart';
import 'package:trade_app_task/core/utils/price_formatter.dart';
import 'package:trade_app_task/features/trading/domain/entities/order.dart';
import 'package:trade_app_task/features/trading/domain/entities/order_side.dart';

class OrderConfirmationScreen extends StatelessWidget {
  const OrderConfirmationScreen({
    super.key,
    required this.order,
    required this.balancePaise,
  });

  final Order order;
  final int balancePaise;

  @override
  Widget build(BuildContext context) {
    final isBuy = order.side == OrderSide.buy;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order confirmation'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 24),
              const Icon(Icons.check_circle, color: AppColors.up, size: 64),
              const SizedBox(height: 12),
              Text(
                '${isBuy ? 'Bought' : 'Sold'} ${order.quantity} ${order.symbol}',
                textAlign: TextAlign.center,
                style: textTheme.titleLarge,
              ),
              const SizedBox(height: 24),
              _DetailRow(label: 'Side', value: isBuy ? 'Buy' : 'Sell'),
              _DetailRow(label: 'Quantity', value: '${order.quantity}'),
              _DetailRow(
                label: 'Executed price',
                value: formatPaise(order.pricePaise),
              ),
              _DetailRow(
                label: 'Order value',
                value: formatPaise(order.valuePaise),
              ),
              _DetailRow(label: 'Time', value: _formatTime(order.placedAt)),
              _DetailRow(label: 'Order ID', value: order.id),
              const Divider(height: 32),
              _DetailRow(
                label: 'Available balance',
                value: formatPaise(balancePaise),
              ),
              const Spacer(),
              FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Done'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _formatTime(DateTime time) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(time.hour)}:${two(time.minute)}:${two(time.second)}';
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(value, style: AppColors.numeric),
        ],
      ),
    );
  }
}
