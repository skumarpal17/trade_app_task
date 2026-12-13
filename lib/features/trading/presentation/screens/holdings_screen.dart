import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trade_app_task/core/theme/app_colors.dart';
import 'package:trade_app_task/core/utils/price_formatter.dart';
import 'package:trade_app_task/features/trading/domain/entities/order_side.dart';
import 'package:trade_app_task/features/trading/presentation/providers/holdings_providers.dart';
import 'package:trade_app_task/features/trading/presentation/providers/trading_providers.dart';
import 'package:trade_app_task/features/trading/presentation/screens/order_history_screen.dart';
import 'package:trade_app_task/features/trading/presentation/widgets/holding_row.dart';
import 'package:trade_app_task/features/trading/presentation/widgets/holdings_sort_menu.dart';
import 'package:trade_app_task/features/trading/presentation/widgets/holdings_summary_card.dart';
import 'package:trade_app_task/features/trading/presentation/widgets/order_ticket_sheet.dart';

class HoldingsScreen extends ConsumerWidget {
  const HoldingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final order = ref.watch(holdingsViewProvider.select((v) => v.order));
    final symbols = order.symbols;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Holdings'),
        actions: [
          if (!order.isEmpty) const HoldingsSortMenu(),
          IconButton(
            tooltip: 'Order history',
            icon: const Icon(Icons.receipt_long),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const OrderHistoryScreen()),
            ),
          ),
        ],
      ),
      body: order.isEmpty
          ? const _EmptyHoldings()
          : Column(
              children: [
                const HoldingsSummaryCard(),
                Expanded(
                  child: ListView.builder(
                    itemCount: symbols.length,
                    findChildIndexCallback: (key) {
                      final index = symbols.indexOf((key as ValueKey<String>).value);
                      return index < 0 ? null : index;
                    },
                    itemBuilder: (_, i) {
                      final symbol = symbols[i];
                      return HoldingRow(
                        key: ValueKey(symbol),
                        symbol: symbol,
                        onTap: () => showOrderTicket(
                          context,
                          symbol: symbol,
                          side: OrderSide.sell,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}

class _EmptyHoldings extends ConsumerWidget {
  const _EmptyHoldings();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balance = ref.watch(tradingAccountProvider.select((a) => a.balancePaise));
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.inventory_2_outlined, size: 48),
            const SizedBox(height: 12),
            Text('No holdings yet', style: textTheme.titleMedium),
            const SizedBox(height: 4),
            const Text(
              'Buy a stock from Watchlist or Markets to see it here.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Text('Available balance', style: textTheme.bodySmall),
            const SizedBox(height: 4),
            Text(
              formatPaise(balance),
              key: const Key('emptyHoldingsBalance'),
              style: AppColors.numeric.merge(textTheme.titleLarge),
            ),
          ],
        ),
      ),
    );
  }
}