import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trade_app_task/features/trading/domain/entities/holdings_sort.dart';
import 'package:trade_app_task/features/trading/presentation/providers/holdings_providers.dart';

class HoldingsSortMenu extends ConsumerWidget {
  const HoldingsSortMenu({super.key});

  static const _labels = {
    HoldingsSortField.profitLoss: 'P&L',
    HoldingsSortField.symbol: 'Symbol',
    HoldingsSortField.currentValue: 'Current value',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sort = ref.watch(holdingsSortProvider);

    return PopupMenuButton<HoldingsSortField>(
      key: const Key('holdingsSortMenu'),
      tooltip: 'Sort',
      icon: const Icon(Icons.sort),
      onSelected: ref.read(holdingsSortProvider.notifier).sortBy,
      itemBuilder: (_) => [
        for (final field in HoldingsSortField.values)
          PopupMenuItem(
            value: field,
            child: Row(
              children: [
                Expanded(child: Text(_labels[field]!)),
                if (field == sort.field)
                  Icon(
                    sort.descending ? Icons.arrow_downward : Icons.arrow_upward,
                    size: 18,
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
