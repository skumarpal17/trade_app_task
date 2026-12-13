import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trade_app_task/core/market_data/presentation/providers/market_data_providers.dart';
import 'package:trade_app_task/core/theme/app_colors.dart';
import 'package:trade_app_task/core/utils/price_formatter.dart';
import 'package:trade_app_task/features/trading/domain/entities/holding.dart';
import 'package:trade_app_task/features/trading/domain/entities/order.dart';
import 'package:trade_app_task/features/trading/domain/entities/order_side.dart';
import 'package:trade_app_task/features/trading/presentation/providers/trading_providers.dart';
import 'package:trade_app_task/features/trading/presentation/widgets/order_ticket_sheet.dart';

class PortfolioScreen extends ConsumerWidget {
  const PortfolioScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = ref.watch(tradingAccountProvider);
    final holdings = account.holdings.values.toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Portfolio'),
          bottom: const TabBar(
            tabs: [Tab(text: 'Holdings'), Tab(text: 'Orders')],
          ),
        ),
        body: Column(
          children: [
            ListTile(
              title: const Text('Available balance'),
              trailing: Text(
                formatPaise(account.balancePaise),
                style: AppColors.numeric.merge(
                  Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: TabBarView(
                children: [
                  holdings.isEmpty
                      ? const Center(child: Text('No holdings yet'))
                      : ListView.separated(
                          itemCount: holdings.length,
                          separatorBuilder: (_, __) => const Divider(height: 1),
                          itemBuilder: (_, i) => _HoldingTile(
                            key: ValueKey(holdings[i].symbol),
                            holding: holdings[i],
                          ),
                        ),
                  account.orders.isEmpty
                      ? const Center(child: Text('No orders yet'))
                      : ListView.separated(
                          itemCount: account.orders.length,
                          separatorBuilder: (_, __) => const Divider(height: 1),
                          itemBuilder: (_, i) =>
                              _OrderTile(order: account.orders[i]),
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HoldingTile extends ConsumerWidget {
  const _HoldingTile({super.key, required this.holding});

  final Holding holding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ltp = ref.watch(liveStockProvider(holding.symbol))?.pricePaise;
    final profitLoss = ltp == null ? null : holding.profitLossPaise(ltp);

    return ListTile(
      onTap: () => showOrderTicket(
        context,
        symbol: holding.symbol,
        side: OrderSide.sell,
      ),
      title: Text(
        holding.symbol,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        '${holding.quantity} shares · Avg ${formatPaise(holding.averagePricePaise)}',
        style: AppColors.numeric,
      ),
      trailing: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            ltp == null ? '—' : formatPaise(holding.currentValuePaise(ltp)),
            style: AppColors.numeric.copyWith(fontWeight: FontWeight.w600),
          ),
          if (profitLoss != null)
            Text(
              formatPaise(profitLoss, signed: true),
              style: AppColors.numeric.copyWith(
                color: AppColors.forChange(profitLoss),
                fontSize: 12,
              ),
            ),
        ],
      ),
    );
  }
}

class _OrderTile extends StatelessWidget {
  const _OrderTile({required this.order});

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
