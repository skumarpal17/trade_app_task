import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trade_app_task/features/stocks/presentation/providers/stock_providers.dart';
import 'package:trade_app_task/features/stocks/presentation/widgets/stock_tile.dart';

class LiveStockTile extends ConsumerWidget {
  const LiveStockTile({
    super.key,
    required this.symbol,
    this.leading,
    this.onTap,
  });

  final String symbol;
  final Widget? leading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stock = ref.watch(liveStockProvider(symbol));

    if (stock == null) {
      return ListTile(
        leading: leading,
        title: Text(symbol),
        subtitle: const Text('Price unavailable'),
      );
    }

    return StockTile(stock: stock, leading: leading, onTap: onTap);
  }
}
