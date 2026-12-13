import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trade_app_task/core/market_data/presentation/providers/market_data_providers.dart';
import 'package:trade_app_task/features/watchlist/presentation/providers/watchlist_providers.dart';

Future<void> showStockPicker(BuildContext context, {required String watchlistId}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => StockPickerSheet(watchlistId: watchlistId),
  );
}

class StockPickerSheet extends ConsumerWidget {
  const StockPickerSheet({super.key, required this.watchlistId});

  final String watchlistId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stocks = ref.watch(stocksProvider);
    final selectedSymbols = ref.watch(
      watchlistProvider.select((s) => s.byId(watchlistId)?.symbols ?? const <String>[]),
    );
    final notifier = ref.read(watchlistProvider.notifier);

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.75,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Add stocks',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  Text('${selectedSymbols.length}/${stocks.length}'),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Done'),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: stocks.length,
                itemBuilder: (_, i) {
                  final stock = stocks[i];
                  return CheckboxListTile(
                    value: selectedSymbols.contains(stock.symbol),
                    onChanged: (_) =>
                        notifier.toggleSymbol(watchlistId, stock.symbol),
                    title: Text(
                      stock.symbol,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(stock.name),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
