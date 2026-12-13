import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trade_app_task/features/orders/presentation/widgets/order_ticket_sheet.dart';
import 'package:trade_app_task/features/stocks/data/datasources/mock_market_feed.dart';
import 'package:trade_app_task/features/stocks/presentation/providers/stock_providers.dart';
import 'package:trade_app_task/features/stocks/presentation/widgets/live_stock_tile.dart';

class StocksScreen extends ConsumerWidget {
  const StocksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stocks = ref.watch(stocksProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Markets'),
        actions: [_TickRateMenu(stockCount: stocks.length)],
      ),
      body: ListView.separated(
        itemCount: stocks.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (_, i) {
          final symbol = stocks[i].symbol;
          return LiveStockTile(
            key: ValueKey(symbol),
            symbol: symbol,
            onTap: () => showOrderTicket(context, symbol: symbol),
          );
        },
      ),
    );
  }
}

class _TickRateMenu extends ConsumerWidget {
  const _TickRateMenu({required this.stockCount});

  final int stockCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rate = ref.watch(tickRateProvider);

    return PopupMenuButton<double>(
      tooltip: 'Tick rate (debug)',
      initialValue: rate,
      onSelected: ref.read(tickRateProvider.notifier).setRate,
      itemBuilder: (_) => [
        for (final option in MarketFeedConfig.tickRateOptions)
          PopupMenuItem(
            value: option,
            child: Text(
              '${option.toStringAsFixed(0)}/s per stock '
              '(${(option * stockCount).toStringAsFixed(0)}/s total)',
            ),
          ),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            const Icon(Icons.speed),
            const SizedBox(width: 4),
            Text('${rate.toStringAsFixed(0)}/s'),
          ],
        ),
      ),
    );
  }
}
