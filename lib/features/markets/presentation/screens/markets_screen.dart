import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trade_app_task/core/market_data/presentation/providers/market_data_providers.dart';
import 'package:trade_app_task/core/market_data/presentation/widgets/live_stock_tile.dart';
import 'package:trade_app_task/features/markets/presentation/widgets/tick_rate_menu.dart';

class MarketsScreen extends ConsumerWidget {
  const MarketsScreen({super.key, required this.onStockTap});

  final ValueChanged<String> onStockTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stocks = ref.watch(stocksProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Markets'),
        actions: [TickRateMenu(stockCount: stocks.length)],
      ),
      body: ListView.separated(
        itemCount: stocks.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (_, i) {
          final symbol = stocks[i].symbol;
          return LiveStockTile(
            key: ValueKey(symbol),
            symbol: symbol,
            onTap: () => onStockTap(symbol),
          );
        },
      ),
    );
  }
}
