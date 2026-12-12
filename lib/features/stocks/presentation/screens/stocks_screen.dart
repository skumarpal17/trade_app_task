import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trade_app_task/features/stocks/presentation/providers/stock_providers.dart';
import 'package:trade_app_task/features/stocks/presentation/widgets/stock_tile.dart';

class StocksScreen extends ConsumerWidget {
  const StocksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stocks = ref.watch(stocksProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Stocks')),
      body: ListView.separated(
        itemCount: stocks.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (_, i) =>
            StockTile(key: ValueKey(stocks[i].symbol), stock: stocks[i]),
      ),
    );
  }
}
