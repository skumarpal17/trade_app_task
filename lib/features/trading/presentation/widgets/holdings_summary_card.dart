import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trade_app_task/core/theme/app_colors.dart';
import 'package:trade_app_task/core/utils/price_formatter.dart';
import 'package:trade_app_task/features/trading/presentation/providers/holdings_providers.dart';
import 'package:trade_app_task/features/trading/presentation/providers/trading_providers.dart';

class HoldingsSummaryCard extends ConsumerWidget {
  const HoldingsSummaryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(holdingsViewProvider.select((v) => v.summary));
    final balance = ref.watch(tradingAccountProvider.select((a) => a.balancePaise));
    final profitLoss = summary.profitLossPaise;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _Metric(
                    label: 'Invested',
                    value: formatPaise(summary.investedPaise),
                  ),
                ),
                Expanded(
                  child: _Metric(
                    label: 'Current value',
                    value: formatPaise(summary.currentValuePaise),
                    alignEnd: true,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              children: [
                Text('Total P&L', style: textTheme.titleSmall),
                const Spacer(),
                Text(
                  '${formatPaise(profitLoss, signed: true)} '
                  '(${formatPercent(summary.profitLossPercent)})',
                  key: const Key('totalPnl'),
                  style: AppColors.numeric.merge(textTheme.titleMedium).copyWith(
                        color: AppColors.forChange(profitLoss),
                      ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text('Available balance', style: textTheme.bodySmall),
                const Spacer(),
                Text(formatPaise(balance), style: AppColors.numeric),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value, this.alignEnd = false});

  final String label;
  final String value;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(label, style: textTheme.bodySmall),
        const SizedBox(height: 4),
        Text(value, style: AppColors.numeric.merge(textTheme.titleMedium)),
      ],
    );
  }
}
