import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trade_app_task/core/market_data/domain/entities/tick_rate.dart';
import 'package:trade_app_task/core/market_data/presentation/providers/market_data_providers.dart';

class TickRateMenu extends ConsumerWidget {
  const TickRateMenu({super.key, required this.stockCount});

  final int stockCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rate = ref.watch(tickRateProvider);

    return PopupMenuButton<double>(
      tooltip: 'Tick rate (debug)',
      initialValue: rate,
      onSelected: ref.read(tickRateProvider.notifier).setRate,
      itemBuilder: (_) => [
        for (final option in TickRate.options)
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
